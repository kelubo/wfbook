# New API 中转 + DSH 报错 `pi-ai stream idle timeout after 300000ms` 排错

> 记录日期：2026年12月28日
> 适用场景：DeepSeek Harness（DSH）通过自定义 / 第三方 `pi-ai` 网关（New API 中转）调用 `deepseek-flash` 等模型时出现流空闲超时。

## 一、报错含义

`pi-ai stream idle timeout after 300000ms` **不是 New API 返回的 HTTP 错误码**，而是客户端（DSH 的 pi-ai 适配器）的空闲看门狗触发：连续 **300 秒（5 分钟）没有收到任何可解析的模型事件**（正文、thinking、工具调用），主动断开并归类为 `TIMEOUT`。

- 内置 DeepSeek Messages 路由报 `DeepSeek Messages stream idle timeout`；自定义 / 第三方 `pi-ai` 路由报本条。
- 重试记录 `(1/5)`：默认自动重试 5 次，退避 0.5s → 10s；「重试延迟 516 毫秒」是**下次重试前的等待时间**，不是本次失败请求的耗时。
- 每次重试都是一次新的计费请求；`retryPolicy` 默认 `normal`，不建议开 `mode: always`。
- **关键坑**：pi-ai 的 SSE 解析器会丢弃 `: keep-alive` 注释帧，只有产出正文 / thinking / 工具调用的事件才重置计时器。所以 New API 或上游光发心跳保活救不了这个超时。

## 二、常见成因

| 类别 | 具体表现 |
|---|---|
| 长 prefill / 缓存冷读 | 上下文极大（如 8 轮 312 步、66.2M tok），缓存未完全命中时首 token 超过 300 秒 |
| New API 渠道问题 | 上游排队、限流、模型映射错误、渠道做「非流式转流式」，导致 5 分钟零数据 |
| 反代 / 网络 | Nginx / Cloudflare 掐长连接或缓冲 SSE；切网后半开连接等满 300 秒才报错 |

## 三、排查与处理顺序

### 01. 先看 New API 日志

找到对应请求，核对首字时间、总耗时、命中渠道与错误码。若为 `504 first_output_timeout` / `502` / `429`，问题在中转或上游渠道，不在 DSH。

### 02. 用 curl 直连 New API 验证流式

```bash
curl -N -m 60 https://<newapi域名>/v1/chat/completions \
  -H "Authorization: Bearer sk-xxx" -H "Content-Type: application/json" \
  -d '{"model":"deepseek-flash","stream":true,"messages":[{"role":"user","content":"你好"}]}'
```

应秒出 `data: {...}`；若迟迟无输出、或攒到最后一次性吐出，就是反代 buffering 或渠道假流式。

### 03. 检查前置反代

- Nginx：`proxy_buffering off;`、`proxy_read_timeout 600s;`、`proxy_http_version 1.1;`
- Cloudflare：代理模式会限制长连接（524 / 100s），建议 DNS Only 或直连。

### 04. New API 后台设置

- 把「流式超时 / 请求超时」调到 600s 以上（须大于客户端阈值），避免中转先于客户端掐断。
- 核对 `deepseek-flash` 的模型映射与渠道是否支持真流式；必要时临时锁定单一渠道测试，关闭强制非流式类选项。

### 05. DSH 侧兜底（仅缓解，非根治）

在 `$DSH_HOME/profiles/<profile>/cordis.patch.yml` 调大 `streamIdleTimeoutMs`（如 `900000`，15 分钟），改完下次请求即生效。代价：真正断线时故障发现更慢；超过新阈值的 prefill 仍会断。

### 06. 会话层面

当前会话过长时开新会话 / 拆分大任务，保持缓存命中率，避免冷 prefill 超过 300 秒。

## 四、判断原则

- 若只是重试 `(1/5)` 且后续成功，无需处理。
- 若连续 5 次全败，按 01 → 02 → 04 查 New API 的首字时间与渠道；绝大多数是长 prefill 或中转 / 反代 5 分钟零数据导致。
- 与 `DeepSeek Messages stream ended before message_stop` 区分：后者是流提前关闭，不在默认重试名单里，需手动重发。

## 参考来源

- DeepSeek Harness 源码复核（`dsh-v0.3.0-rc.4`）：`llm-pi-ai/src/adapter.ts`、`llm-deepseek/src/transport.ts`、`retry-policy.ts`
- https://mirasim.ai/writing/zh/deepseek-harness-transport-failed
- https://github.com/CSUNX233/Sparkle-Qwen27b-Kvmem-ninfer/blob/main/docs/DSH_STREAM_TIMEOUT.md
- https://dsh-plugin.org/zh/tutorials/pi-ai-sse-keepalive-idle
