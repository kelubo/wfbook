# New API 中转 + DSH 报错 `pi-ai stream idle timeout after 300000ms` 详细排查过程

> 记录日期：2026年12月28日
> 适用场景：DeepSeek Harness（DSH）通过自定义 / 第三方 `pi-ai` 网关（New API 中转）调用 `deepseek-flash` 等模型时出现流空闲超时。

## 一、先搞清为什么偏偏是 300 秒

这条链路上有**三个独立的 300 秒阈值**，谁先到谁报：

| 层级 | 参数 / 机制 | 默认 | 超时后的表现 |
|---|---|---|---|
| DSH 适配器看门狗 | `streamIdleTimeoutMs` | 300000 ms | `pi-ai stream idle timeout after 300000ms` |
| Node 内置 `fetch`（undici） | `headersTimeout` / `bodyTimeout` | 300000 ms | `UND_ERR_HEADERS_TIMEOUT` / `UND_ERR_BODY_TIMEOUT`，界面常显示 `Failure reason: terminated` |
| New API 中转 | `STREAMING_TIMEOUT`（流式一次回复超时） | 300 s（旧版 60 s） | 中转主动掐断流，日志出现超时记录 |

所以**只调 DSH 的 `streamIdleTimeoutMs` 往往不够**：它会把报错从 `pi-ai stream idle timeout` 换成 `terminated`，五分钟这个点还在。这是排查时最容易踩的坑。

另外两个机制必须知道：

- `pi-ai` 的 SSE 解析器**丢弃 `: keep-alive` 注释帧**，只有产出正文 / thinking / 工具调用的事件才重置看门狗。中转或上游光发心跳保活救不了。
- `重试 (1/5)` 属于 `TIMEOUT` 的 `normal` 策略：默认最多重试 5 次，退避 0.5s → 10s；`重试延迟 516 毫秒` 是**下一次重试前的等待**，不是失败请求耗时。每次重试都是一次新的计费请求，`mode: always` 不建议开。

## 二、排查前先固定现场（01）

- 报错的精确时间（到秒），便于和 New API 日志对齐
- DSH 版本、profile 名、模型名（`deepseek-flash`）、所用自定义提供方名称
- New API 域名、命中渠道、是否经过 Nginx / Cloudflare / 代理软件
- 会话状态：如 `8 轮 312 步 · 66.2M tok · 缓存命中 92%`
- 报错前后是否切过网络、切过后台、改过系统提示词或工具清单

## 三、分段定位：从 New API 往两头查（02 ~ 07）

### 02. 查 New API 后台日志

打开「日志」页，按时间找到这条请求，重点看 5 列：**首字时间、总耗时、渠道、状态码、错误信息**。

| 日志现象 | 结论 |
|---|---|
| `504 first_output_timeout` 或上游超时 | 上游或渠道在 300s 内没吐第一个字，问题在渠道侧 |
| `502` / `550` | 网关或中转本身出错，核对端点与渠道 |
| `429` | 上游限流或并发超限 |
| `400` / `404` | 模型名映射错、请求格式不被渠道接受 |
| 日志里根本没有这条请求 | 请求没到 New API，查 DSH 的 baseURL、代理、DNS |

### 03. 必要时直接查 New API 数据库

后台日志被截断或想按首字时间排序时，可查 `logs` 表（SQLite 默认 `one-api.db`，MySQL 看 `SQL_DSN`）。字段名随版本变化，先看结构再查：

```sql
PRAGMA table_info(logs);          -- SQLite；MySQL 用 DESC logs;
SELECT id, created_at, channel_id, model_name, use_time,
       first_response_time, is_success, failure_reason
FROM logs ORDER BY id DESC LIMIT 20;
```

把 `first_response_time` 排一下：如果大请求普遍 > 240s，就是长 prefill / 缓存冷读，不是网络断线。

### 04. 用带时间戳的 curl 做三段对照

分别测「客户端 → New API」「New API 主机 → 上游官方」「绕过反代直连源站」，把故障锁死在一段。

```bash
curl -N -m 400 https://<newapi域名>/v1/chat/completions \
  -H "Authorization: Bearer sk-xxx" -H "Content-Type: application/json" \
  -d '{"model":"deepseek-flash","stream":true,"messages":[{"role":"user","content":"你好"}]}' \
  | while IFS= read -r line; do printf '%s %s\n' "$(date +%T)" "${line:0:160}"; done
```

判读标准（先发短问题，再发一条贴近现场长度的长问题对比）：

- **1 秒内出现第一行 `data:`**，随后间隔均匀 → 短链路正常，问题只在长上下文 / 缓存冷读
- **一直无输出直到 300s 附近断开** → 上游 prefill 超时或渠道卡死
- **中途静默 ≥ 300s 后断开** → 上游生成长 thinking / 长工具参数期间无有效事件
- **攒到结束一次性吐出全部内容** → 反代开启了 SSE 缓冲（假流式）
- **短问题正常、长问题必在 300s 断** → 基本可判定为缓存未命中导致的冷 prefill

在 New API 所在主机上把地址换成上游官方端点再测一次：若直连上游秒回、经 New API 卡住，问题就在 New API 的模型映射或渠道选择。

### 05. 核对 New API 配置与渠道

检查 `.env` 或 compose 的 `environment`：

```yaml
environment:
  - STREAMING_TIMEOUT=900     # 默认 300s，建议调大且与 DSH 错开
  # RELAY_TIMEOUT 保持不设置（默认 0 = 不限）
```

官方明确警告：**不要设短 `RELAY_TIMEOUT`**，否则上游可能已完成并计费、本地却因超时未记账，造成计费不同步。

同时逐项核对：

- `deepseek-flash` 的模型映射是否指向正确渠道，该渠道是否支持真流式
- 是否开了「非流式转流式」类选项（会攒完再吐，直接触发空闲超时）
- 渠道权重 / 自动重试是否把请求甩到了慢渠道，可临时**锁定单一渠道**复测
- 令牌与渠道的限流、并发上限、余额

### 06. 核对反代与网络

- Nginx 前置：`proxy_buffering off;`、`proxy_request_buffering off;`、`proxy_read_timeout 600s;`、`proxy_http_version 1.1;`
- Cloudflare 代理模式有长连接限制（524 / 100s），建议 DNS Only 或直连
- DSH 不读系统代理，需 `HTTPS_PROXY` / `HTTP_PROXY` 指向代理软件的 **HTTP 端口**（写 `socks5://` 会被跳过），或开 TUN；写进 `$DSH_HOME/.env` 也可
- 若切过网络 / 手机切后台，旧 TCP 半开连接可能一直挂到 300s 才报错，重连或换网络复测

### 07. 核对 DSH 三层超时配置

配置文件在 `$DSH_HOME/profiles/<profile>/cordis.patch.yml`（`dsh web` 默认 `~/.dsh/profiles/web/cordis.patch.yml`）。只写要覆盖的字段：

```yaml
# 提供商层：名字以「设置 → 模型」里的自定义提供方为准
llm-pi-ai:
  providers:
    newapi:
      streamIdleTimeoutMs: 600000   # 看门狗 10 分钟
      timeoutMs: 600000             # SDK/HTTP 请求超时

# 进程级 Node fetch 层（需安装 model-expand 插件；或用界面「请求超时」一次同步四处）
- id: model-expand
  config:
    headersTimeoutMs: 600000
    bodyTimeoutMs: 600000
```

不装该插件时，单改 `streamIdleTimeoutMs` 很可能只把报错换成 `terminated`；界面「设置 → 模型 → 请求超时」填一个数会把 `headersTimeoutMs`、`bodyTimeoutMs`、`timeoutMs`、`streamIdleTimeoutMs` 四处一起改，改完下一次请求生效，无需重启。

## 四、按现象直接对号入座（08）

| 现象 | 根因 | 处置 |
|---|---|---|
| 短问题秒回，长问题必在 300s 断 | 上下文过大、缓存冷读、prefill > 300s | 拆小任务 / 开新会话，调大三层超时 |
| curl 经 New API 卡住，直连上游秒回 | 渠道映射错、假流式、慢渠道 | 修正模型映射，关非流式转换，锁定渠道 |
| curl 经反代攒到最后一次性吐出 | 反代 buffering | 关 `proxy_buffering`，调大 `proxy_read_timeout` |
| 报错变成 `Failure reason: terminated` | Node undici `headersTimeout` / `bodyTimeout` 先火 | 同步调大 `headersTimeoutMs` / `bodyTimeoutMs` |
| 切网 / 切后台后出现 | 半开连接 | 重连、换网络；DSH 重启 |
| 缓存命中率突然下降 | 前缀变了（系统提示词 / 工具 schema / 模型切换） | 恢复稳定前缀，避免频繁换模型 |

## 五、修复后验证与防复发（09）

参数搭配的原则是**让中转比客户端更晚超时，客户端比上游正常 prefill 更晚超时**，例如：

`New API STREAMING_TIMEOUT=900s` > `DSH streamIdleTimeoutMs=600000ms` ≈ `undici bodyTimeoutMs=600000ms`

验证步骤：

1. 用同一条曾失败的长请求复跑，确认返回 `[DONE]` 且无重试记录
2. 用 60s / 180s / 360s 梯度的问题压测，记录首字时间与最大 chunk 静默间隔
3. 在 New API 日志核对 `first_response_time` 是否稳定低于阈值
4. 观察缓存命中率是否回到 90% 以上

防复发：长会话定期开新会话或压缩，保持系统提示词与工具清单稳定以复用 KV Cache；关注 New API 首字时间趋势；记住每次重试都计费，不要长期开 `mode: always`。

## 六、常见误判

- **误当余额 / 鉴权问题**：401/402/403 会明确带状态码，不会报 idle timeout
- **以为加心跳就能解决**：SSE 注释帧不重置 pi-ai 看门狗
- **只调 DSH 或只调 New API**：三层 300 秒必须一起错开，否则故障只是换个报错文案
- **把 `重试延迟 516 毫秒` 当请求耗时**：那只是退避等待时间

## 参考来源

- DeepSeek Harness 源码复核（`dsh-v0.3.0-rc.4`）：`llm-pi-ai/src/adapter.ts`、`llm-deepseek/src/transport.ts`、`retry-policy.ts`
- https://mirasim.ai/writing/zh/deepseek-harness-transport-failed
- https://github.com/CSUNX233/Sparkle-Qwen27b-Kvmem-ninfer/blob/main/docs/DSH_STREAM_TIMEOUT.md
- https://dsh-plugin.org/zh/tutorials/pi-ai-sse-keepalive-idle
- https://docs.newapi.ai/docs/installation/config-maintenance/environment-variables
- https://github.com/Jie2GG/deepseek-harness-plugins/raw/refs/heads/main/model-expand/docs/DETAIL.zh.md
