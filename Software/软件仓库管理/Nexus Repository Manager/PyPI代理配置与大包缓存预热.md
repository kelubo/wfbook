# Nexus PyPI 代理配置与大包缓存预热

> 环境：`repository`（Nexus 主机，`192.168.4.16:8081`）与 `gpu-dev3`（conda 环境 `/opt/miniconda3/envs/xinference`）。记录日期：2026年12月25日。

## 一、仓库地址与 pip 接入

Nexus 3 的 PyPI 仓库基路径为 `http://192.168.4.16:8081/repository/pypi/`，pip 使用的简单索引入口通常是其下的 `/simple/`，先探测确认：

```bash
curl -I http://192.168.4.16:8081/repository/pypi/
curl -I http://192.168.4.16:8081/repository/pypi/simple/
curl -s http://192.168.4.16:8081/repository/pypi/simple/ | head -20
curl -I http://192.168.4.16:8081/repository/pypi/simple/xinference/
```

HTTP 明文源必须加 `--trusted-host`：

```bash
python -m pip install --no-cache-dir -U --retries 10 --timeout 120 \
    --trusted-host 192.168.4.16 \
    -i http://192.168.4.16:8081/repository/pypi/simple \
    "xinference>=5.0"
```

永久设为默认源（配置写在 `~/.config/pip/pip.conf`，对所有 conda 环境生效）：

```bash
python -m pip config set global.index-url http://192.168.4.16:8081/repository/pypi/simple
python -m pip config set global.trusted-host 192.168.4.16
python -m pip config list
```

临时覆盖用环境变量，不改配置：

```bash
PIP_INDEX_URL=http://192.168.4.16:8081/repository/pypi/simple \
PIP_TRUSTED_HOST=192.168.4.16 \
python -m pip install "xinference>=5.0"
```

conda 环境内一律用 `python -m pip`，避免裸 `pip` 指向其他环境；`pip config set` 是用户级共享配置。

## 二、仓库类型判断

| 类型 | 效果 |
|---|---|
| proxy | 按需回源 PyPI 并缓存，首次慢、后续走本地 |
| group | 合并 proxy + hosted，公私包统一一个 URL（推荐） |
| hosted | 只有手工上传的包，不能回源 |

判断：`curl -s http://192.168.4.16:8081/repository/pypi/simple/ | grep -c '<a '`，列出几百上千个包即 proxy/group，只有几个自建包则是 hosted。上传私有包用 `python -m twine upload --repository-url http://192.168.4.16:8081/repository/pypi-hosted/ dist/*`。

## 三、大包回源超时：现象与根因

在 `gpu-dev3` 上装 `xinference>=5.0` 时，小包正常，拉 `torch` 反复失败：

```
WARNING: Retrying ... after connection broken by 'ReadTimeoutError(
"HTTPConnectionPool(host='192.168.4.16', port=8081): Read timed out. (read timeout=120.0)")':
/repository/pypi/packages/torch/2.16.0/torch-2.16.0-cp311-cp311-manylinux_2_28_x86_64.whl
```

`torch` 2.16.0 的 cp311/manylinux_2_28 wheel 为 **521.8 MiB**，还会连带 `nvidia-*-cu*` 等依赖，总量 3 GiB 以上。

在 Nexus 主机 `repository` 上验证回源连通性与速度：

```bash
curl -I -m 20 https://pypi.org/simple/torch/
curl -I -m 20 https://files.pythonhosted.org/

URL=$(curl -s https://pypi.org/pypi/torch/2.16.0/json | \
  python3 -c "import sys,json; d=json.load(sys.stdin); \
  print([u['url'] for u in d['urls'] if 'cp311-cp311-manylinux_2_28_x86_64.whl' in u['filename']][0])")
echo "$URL"
curl -L -o /dev/null --max-time 3600 \
  -w "http=%{http_code} size=%{size_download} speed=%{speed_download}B/s time=%{time_total}s\n" "$URL"
```

2026-12-25 实测结果：

- `https://pypi.org/simple/torch/` → `HTTP/2 200`，正常；
- `https://files.pythonhosted.org/` 根路径 → `HTTP/2 404`（根路径无文件，Varnish 正常应答，说明 CDN 可达）；
- 实际 wheel：`https://files.pythonhosted.org/packages/1d/a6/920a534c839b3f833af34c9c7f623ece22328ed37a08af1587a1fc805b93/torch-2.16.0-cp311-cp311-manylinux_2_28_x86_64.whl`
- 下载 18 秒仅得 1.39 MiB，平均 80.8 kB/s、瞬时 147.2 kB/s，预计耗时约 1 小时 52 分。

**结论**：不是网络不通，而是 Nexus 到 `files.pythonhosted.org` 的回源带宽只有 0.08–0.15 MB/s，单个 521.8 MiB 的 wheel 要 1–2 小时，远超 Nexus 默认读超时（60 秒）与 pip 的 `--timeout 120`。

## 四、处理办法

### 1. 调大超时

Nexus 管理界面：**齿轮 → HTTP**，将 Connection timeout / Read timeout 调至 600 秒以上（按实测 0.1 MB/s 的速度，若要直连上游完成 521.8 MiB 需调到 7200 秒以上）；仓库的 **HTTP request settings** 中若有同名项一并调整。若 `8081` 前有 Nginx 反代，同步设 `proxy_read_timeout 600;`、`proxy_buffering off;`（参见 `Nexus_Repository_Manager.md` 反代配置范例）。

### 2. 换回源上游（更实用）

把该 proxy 仓库的 **Remote Storage** 从 `https://pypi.org` 改为国内镜像，如 `https://pypi.tuna.tsinghua.edu.cn` 或 `https://mirrors.aliyun.com/pypi`，先在 Nexus 主机测镜像下载速度，通常比直连 `files.pythonhosted.org` 快一到两个数量级。pip 侧地址不变。

### 3. 主动预热缓存

Nexus proxy 是 pull-through 缓存，只有请求指向 Nexus 地址 `http://192.168.4.16:8081/repository/pypi/...` 才会触发回源并写入 blob store；直接 `curl files.pythonhosted.org` 只测速、不进缓存。

单包预热（必须等完整返回 200）：

```bash
curl -L --fail --max-time 3600 -o /dev/null \
  -w "http=%{http_code} size=%{size_download} time=%{time_total}s\n" \
  http://192.168.4.16:8081/repository/pypi/packages/torch/2.16.0/torch-2.16.0-cp311-cp311-manylinux_2_28_x86_64.whl
```

批量预热全部依赖：先用 `--dry-run --report` 解析清单（只下元数据），再逐个请求：

```bash
python -m pip install --dry-run --report /tmp/req.json --ignore-installed \
    --trusted-host 192.168.4.16 \
    -i http://192.168.4.16:8081/repository/pypi/simple "xinference>=5.0"

python - <<'PY'
import json
d = json.load(open('/tmp/req.json'))
with open('/tmp/urls.txt','w') as f:
    for i in d.get('install', []):
        u = (i.get('download_info') or {}).get('url')
        if u and u.startswith('http://192.168.4.16'):
            f.write(u + '\n')
PY

xargs -P 2 -I{} sh -c \
  'curl -fsSL --max-time 3600 -o /dev/null -w "%{http_code} %{size_download} {}\n" "{}" || echo "FAIL {}"' \
  < /tmp/urls.txt | tee /tmp/preheat.log
```

确认无 `FAIL` 后再跑 `python -m pip install`，全部命中本地缓存。Nexus 界面 **Browse → pypi** 可查看已缓存的 asset。

注意 **Negative Cache**：proxy 仓库默认启用「Not found cache」，TTL 1440 分钟（24 小时），之前回源失败被记为不可用的 URL 短时间内不会重试；预热前可点一次 **Invalidate cache**（同时清除负缓存）。

### 5. 实机配置核对（2026-12-25）

`repository` 的 `pypi` 仓库设置页实测：`Type: proxy`、`Remote storage: https://pypi.tuna.tsinghua.edu.cn/`（已改为清华镜像）、`Maximum component age: 1440`、`Auto blocking enabled: 勾选`。

**关键坑**：`Auto blocking enabled` 会在远程端被判定为不可达/无响应时自动阻断该仓库的出站连接。连续多次大包回源超时后极易触发，此后无论把 pip 超时调多大，Nexus 都不再回源。处理顺序：

1. 先取消勾选 `Auto blocking enabled` 并保存（大包预热期间保持关闭）；
2. 点顶部 **Invalidate cache** 清除负缓存及已触发的阻断状态；
3. 在 Nexus 主机测清华镜像拉同一 wheel 的速度（路径与 PyPI 一致，仅替换域名）：
   ```bash
   curl -L -o /dev/null --max-time 600 \
     -w "http=%{http_code} size=%{size_download} speed=%{speed_download}B/s time=%{time_total}s\n" \
     https://pypi.tuna.tsinghua.edu.cn/packages/1d/a6/920a534c839b3f833af34c9c7f623ece22328ed37a08af1587a1fc805b93/torch-2.16.0-cp311-cp311-manylinux_2_28_x86_64.whl
   ```
4. 确认速度正常后再执行单包/批量预热。仓库页面向下还有 `Maximum metadata age`、`Not found cache TTL` 与 HTTP 超时项，可一并把读超时调到 600 秒以上。

**清华源实测对比**（2026-12-25，同一 `torch-2.16.0-cp311-...whl`、521.8 MiB）：直连 `files.pythonhosted.org` 平均 80.8 kB/s、瞬时 147.2 kB/s（预计 1 小时 52 分）；清华镜像平均 4.98 MB/s、当前 5.84 MB/s（预计 1 分 44 秒），快约 50 倍。因此换上游后仍需把 Nexus 的 HTTP Read timeout 调到 600 秒——104 秒的回源耗时超过默认 60 秒。预热与安装命令：

```bash
curl -L --fail --max-time 600 -o /dev/null \
  -w "http=%{http_code} size=%{size_download} time=%{time_total}s\n" \
  http://192.168.4.16:8081/repository/pypi/packages/torch/2.16.0/torch-2.16.0-cp311-cp311-manylinux_2_28_x86_64.whl

python -m pip install --no-cache-dir -U --timeout 600 --retries 3 \
    --trusted-host 192.168.4.16 \
    -i http://192.168.4.16:8081/repository/pypi/simple "xinference>=5.0"
```

**pip 默认 15 秒超时坑**：若安装命令未显式加 `--timeout`，pip 对大 wheel 报 `ReadTimeoutError(... read timeout=15)`（例如 `nvidia-cublas==13.4.3.11`）。小元包（如 `cuda_toolkit` 2.6 kB）瞬间通过，几百 MB 的 `nvidia-*` wheel 首次回源必然超过 15 秒。可先对报错 URL 单独预热，再带 `--timeout 600 --retries 3` 安装：

```bash
curl -L --fail --max-time 600 -o /dev/null \
  -w 'http=%{http_code} size=%{size_download} time=%{time_total}s\n' \
  http://192.168.4.16:8081/repository/pypi/packages/nvidia-cublas/13.4.3.11/nvidia_cublas-13.4.3.11-py3-none-manylinux_2_27_x86_64.whl
```

若该 curl 约 60 秒就断，则是 Nexus 侧 HTTP Read timeout 未生效或 Auto blocking 再次触发，需回界面检查并 `Invalidate cache`。

### 6. 真正根因：Nexus JVM 堆打满（2026-12-25 实测）

`repository` 为非 Docker 部署，日志在 `/opt/sonatype-work/nexus3/log/nexus.log`（`/etc/systemd/system/nexus.service` 通过 `/etc/init.d/nexus start` 启动；`TimeoutSec=600` 仅为 systemd 启停超时）。日志显示 15:43:22 配置已为 `autoBlock=false, blocked=false, remoteUrl=https://pypi.tuna.tsinghua.edu.cn/`，但 15:46:58 起堆占用从 88% 持续飙升至 **97%（2.6 GB / 2.6 GB）**，反复报 `CRITICAL heap usage`，`G1 Old Gen` 1.4 GB、`Eden` 1.2 GB 无法回收。

Nexus 代理大 wheel 时会在 JVM 堆中缓冲，默认仅 2.6 GB 堆，连续回源 `torch`（521.8 MiB）与 `nvidia-*` 大包即撑爆堆，导致 Nexus 停止向客户端吐数据，表现为 curl 长时间 0 字节、pip 报 `ReadTimeoutError`。

处理：

1. 查看物理内存与堆参数，并确认实际运行的安装目录（可能有多个版本残留，只改正在用的那份 `nexus.vmoptions`）：
   ```bash
   free -h
   ps -ef | grep -i nexus | grep -v grep
   grep -nE 'NEXUS_HOME|APP_DIR|INSTALL_DIR|vmoptions' /etc/init.d/nexus
   find /opt /usr -name 'nexus.vmoptions' 2>/dev/null
   ```
   本机实测：内存 7.2 GiB（可用 3.4 GiB，buff/cache 3.6 GiB，Swap 4 GiB），`/opt` 下有 `nexus-3.90.1-01` 与 `nexus-3.85.0-03` 两份，`ps -ef` 确认实际运行 **`/opt/nexus-3.90.1-01`**（`3.85.0-03` 为旧版残留），堆参数在 `/opt/nexus-3.90.1-01/bin/nexus.vmoptions` 中而非 `nexus.properties`，原值 `-Xms2703m -Xmx2703m`。**7.2 GiB 机器建议改为 `-Xms3072m -Xmx3072m`（Xms=Xmx 避免堆伸缩）**；直接给 4G 堆加 2G direct memory 会逼近物理上限、引发 swap 抖动。若 3G 下仍报 `CRITICAL heap usage` 再升到 3584m–4096m。修改前备份，改后 `systemctl restart nexus`，用 `/opt/sonatype-work/nexus3/log/jvm.log` 与 `nexus.log` 确认生效。
2. `systemctl restart nexus` 释放堆，恢复后点一次 **Invalidate cache**；
3. 预热改串行 `xargs -P 1`，同时 `tail -f /opt/sonatype-work/nexus3/log/nexus.log` 观察堆占用，不再出现 `CRITICAL heap usage` 即稳定；
4. 若物理内存无法加大堆，则大包改手工下载后用 **Upload component** 传至 `pypi-hosted`，配合 `pypi-group` 合并 proxy + hosted 使用。

**单包卡住的定位技巧**（以 `nvidia-cublas==13.4.3.11` 为例）：2026-12-25 实测 Nexus 地址 `curl` 近 2 分钟 0 字节，而清华 simple 页面 HTTP 200 且 `grep -c '13\.4\.3\.11'` 为 2，证明源站有该版本（URL 提取为空仅因清华 simple 页面 href 非 `https://` 绝对形式）。用 PyPI JSON 取路径再替换域名，可得到清华直链用于测速或手工下载：

```bash
URL=$(curl -s https://pypi.org/pypi/nvidia-cublas/13.4.3.11/json | \
  python3 -c 'import sys,json; d=json.load(sys.stdin); \
  print([u["url"] for u in d["urls"] if "manylinux_2_27_x86_64" in u["filename"]][0])')
TURL=${URL/https:\/\/files.pythonhosted.org/https:\/\/pypi.tuna.tsinghua.edu.cn}
echo "$TURL"
curl -L -o /dev/null --max-time 300 "$TURL"
```

清华直链速度正常而 Nexus 卡住，即可确认是 Nexus 侧堆不足或负缓存（TTL 1440 分钟）作祟：改堆重启 → **Invalidate cache** → 串行单包预热；仍失败则用 `$TURL` 手工下载并 Upload component 到 `pypi-hosted`。

**国内镜像源实测对比**（2026-12-25，`repository` 主机对 `nvidia_cublas-13.4.3.11-py3-none-manylinux_2_27_x86_64.whl` 取前 2 MiB 测速）：

| Remote Storage | 结果 |
|---|---|
| `https://mirrors.cloud.tencent.com/pypi` | **11.8 MB/s**（HTTP 206，推荐） |
| `https://repo.huaweicloud.com/repository/pypi` | 3.0 MB/s（HTTP 206，备选） |
| `https://mirrors.aliyun.com/pypi` | 1.1 MB/s（HTTP 206，偏慢） |
| `https://pypi.mirrors.ustc.edu.cn/pypi` | 404（路径不对/不可用） |
| `https://pypi.tuna.tsinghua.edu.cn/` | 页面正常，但 Nexus 回源该包长时间 0 字节 |

测速方法（可复用于其他包）：

```bash
PART=$(curl -s https://pypi.org/pypi/<包名>/<版本>/json | \
  python3 -c 'import sys,json; d=json.load(sys.stdin); \
  print([u["url"] for u in d["urls"] if "<平台关键字>" in u["filename"]][0].split("files.pythonhosted.org")[1])')
curl -L --max-time 20 -r 0-2097151 -o /dev/null \
  -w 'http=%{http_code} size=%{size_download} speed=%{speed_download}B/s\n' \
  "<镜像源前缀>$PART"
```

切换源后必须点 **Invalidate cache** 清旧负缓存；腾讯云源 11.8 MB/s 下 521.8 MiB 的 torch 约 45 秒，低于 Nexus 默认 60 秒读超时。

### 4. 兜底：反向预热

若 Nexus 回源始终不可接受，可在能快速下载的机器上 `pip download "xinference>=5.0" -d ./wheels`，通过 Nexus 界面 **Upload component** 传到 `pypi-hosted`，再建 `pypi-group` 合并 hosted 与 proxy，pip 指向 group 地址。大包手工入库，其余继续走代理缓存。
