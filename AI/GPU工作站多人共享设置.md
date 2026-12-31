# GPU 工作站多人共享设置（单张 48GB RTX 4090D）

> 场景：一台工作站，单张 48GB RTX 4090D 显卡，供多位同事共用。一部分人用它跑通义千问（Qwen）大模型，另一部分人用它跑 GPU 程序（训练、推理实验、CUDA 程序）。
>
> 核心矛盾只有一条：**这张卡不支持 MIG，48GB 显存是一整块，谁占满，其他人就 OOM。** 所有设置都围绕"如何让大模型服务主动让出显存 + 程序侧自律 + 一套团队约定"展开。

## 一、先确认硬件：这台卡到底是什么

在配置软件之前，先按 `硬件/GPU/GPU.tex` 的验机章节把卡核实清楚。这台是 4090D 48GB，属于改装卡，多人长期运行前必须确认稳定性。

```bash
# 1. 确认设备名与显存总量
nvidia-smi --query-gpu=name,memory.total --format=csv,noheader

# 2. 确认设备 ID：4090D 应为 10de:2685（标准 4090 是 10de:2684）
lspci -nn | grep -i nvidia

# 3. 确认 SM 数量：4090D 为 114（标准 4090 为 128）
python3 -c "import torch; print(torch.cuda.get_device_properties(0).multi_processor_count)"

# 4. 满显存稳定性测试：申请约 45GiB 并持续 30 分钟，同时观察温度与报错
watch -n 2 nvidia-smi
```

关于 MIG：消费级 Ada 核心（包括 4090/4090D）**没有硬件切分功能**，`nvidia-smi` 里 MIG 状态显示 `N/A`。不要在这张卡上寻找 MIG 配置入口，它不存在。

改装卡的额外风险：无 ECC、显存温度难以读取、非原厂固件。给多人 7×24 使用前，建议做一次满显存测试，并考虑把功耗墙略微调低（例如 450W 降到 400W）换取长期稳定。

## 二、架构决策：服务化，而不是各自起模型

**最关键的一条**：跑 Qwen 的同事**不要**每人 `ollama run` 或各自加载一份模型。48GB 装不下两份 32B，更别说 70B。正确做法是：

| 角色 | 用法 | 显存占用 |
|---|---|---|
| 用 Qwen 的同事 | 访问**一个常驻的 vLLM 服务**，通过 API / 网页使用 | 服务只加载一份权重，约 30GB |
| 跑程序的同事 | SSH 登录，各用各的 Python 环境 | 按需申请，剩余约 17GB |

两类负载天然分开，唯一的冲突点就是显存预算。这样既避免重复加载，也便于统一限流、鉴权和监控。

整体分层：

```
用户层    Qwen 同事 → 网页/API        程序同事 → SSH + 各自环境
   ↓                    ↓                        ↓
服务层    Open WebUI（鉴权）       vLLM 常驻服务（限额）    conda/venv
   ↓                    ↓                        ↓
系统层    Ubuntu 24.04 + NVIDIA 驱动 + 用户/目录隔离
   ↓
硬件层    单张 48GB RTX 4090D（无 MIG，显存是唯一硬约束）
```

## 三、系统层一次性设置

这几步由管理员做一次，之后不用再动。

### 1. 系统与驱动

- Ubuntu 24.04 LTS，安装 NVIDIA 专有驱动（建议 550 以上）+ CUDA Toolkit。
- 驱动只装一份，**不允许任何同事自行 `apt upgrade` 驱动**——驱动升级后 vLLM/CUDA 版本要重新对齐。

### 2. 用户与目录隔离

```bash
# 每个同事一个独立账户，家目录分开
sudo adduser zhangsan
sudo adduser lisi

# 公共模型放只读目录，避免互相覆盖
sudo mkdir -p /srv/models /data
sudo chmod 755 /srv/models
```

Ubuntu 上 NVIDIA 驱动安装后 `/dev/nvidia*` 默认所有用户可访问，一般不需要额外配组。如果发行版限制访问，再把用户加入 `video` 组。

### 3. 环境隔离

每人用自己的 conda 或 venv，公共模型和数据放只读共享目录。禁止把模型下载到各自家目录——那会造成几十 GB 的重复副本。

## 四、Qwen 常驻服务：vLLM + 显存限额

### 1. 安装

```bash
sudo apt install -y python3-venv
python3 -m venv /opt/vllm
source /opt/vllm/bin/activate
pip install -U vllm
```

### 2. 模型选择

| 模型 | 权重显存 | 适用性 |
|---|---|---|
| Qwen3-32B-AWQ | 约 20GB | **推荐**，留出充足余量给程序 |
| Qwen3-30B-A3B-AWQ（MoE） | 官方无此仓库 | 2026-12-29 API 核对 ModelScope `Qwen` 官方无 AWQ 版，仅 `Qwen/Qwen3-30B-A3B-Instruct-2507-FP8`（29.05 GiB；AWQ 只有社区版） |
| Qwen3-70B Q4（约 43GB） | 约 43GB | 48GB 装不下权重 + KV cache，不建议常驻 |

### 3. 启动命令

```bash
vllm serve Qwen/Qwen3-32B-AWQ \
  --quantization awq \
  --gpu-memory-utilization 0.62 \
  --max-model-len 8192 \
  --max-num-seqs 8 \
  --api-key your-token \
  --host 0.0.0.0 --port 8000
```

关键参数解释：

- `--gpu-memory-utilization 0.62`：**不要开满**。默认值 0.90 会吃掉约 43GB，跑程序的同事立刻没显存。0.62 约 30GB，留 17GB 给程序。
- `--max-model-len 8192`：上下文别开满。开 128K 会在启动时因 KV cache 需求过大直接失败。可按需调到 16384。
- `--max-num-seqs 8`：限制并发数，保证每人速度稳定。
- `--api-key`：只保护部分端点，不能当成完整鉴权方案（见下）。

### 4. 用 systemd 托管

写成服务，开机自启、崩溃自拉起。`/etc/systemd/system/vllm.service`：

```ini
[Unit]
Description=vLLM Qwen Service
After=network.target

[Service]
Type=simple
User=root
Environment="PATH=/opt/vllm/bin:/usr/local/bin:/usr/bin:/bin"
ExecStart=/opt/vllm/bin/vllm serve Qwen/Qwen3-32B-AWQ \
  --quantization awq \
  --gpu-memory-utilization 0.62 \
  --max-model-len 8192 \
  --max-num-seqs 8 \
  --api-key your-token \
  --host 127.0.0.1 --port 8000
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now vllm
sudo systemctl status vllm
```

注意：systemd 示例里 `--host` 绑到 `127.0.0.1`，由反代对外提供——比直接 `0.0.0.0` 安全。

### 5. 鉴权：别只靠 api-key

vLLM 文档明确说 `--api-key` 只保护部分端点。正确做法是前面挂一层带用户账户的服务：

- **Open WebUI**（推荐）：提供网页界面和用户账户，同事用各自账号登录，体验最好。
- **Nginx 反代 + Basic Auth**：轻量方案，适合只用 API 的场景。

无论哪种，服务只监听内网，不要暴露公网。

### 6. 显存预算表（48GB 总量）

| 用途 | 显存占用 | 说明 |
|---|---|---|
| Qwen3-32B AWQ 权重 | 约 20GB | 常驻 |
| 8K 上下文 KV cache（8 并发） | 约 8–10GB | 随并发和长度增长 |
| vLLM 服务合计 | 约 30GB | 限额 0.62 |
| **留给 GPU 程序** | **约 17GB** | 够跑多数训练/推理实验 |

如果同事要跑 70B Q4（约 43GB），那就别想同时跑程序了——48GB 装不下 43GB 权重 + KV cache。这种情况要么降精度/降模型，要么走分时独占（见第八节），但后者在多人团队里通常不现实。

## 五、"同时用"到底意味着什么：显存能分，算力要排队

"同时用"要分两层看，它们的规则完全不同——这是理解单卡共享的关键。

### 显存：可以真正同时共存

只要预算卡住，两类负载可以稳定共存、互不 OOM：

- vLLM 用 `--gpu-memory-utilization 0.62` 把上限锁在约 30GB；
- 程序侧用 `set_per_process_memory_fraction` 把各自上限锁在 17GB 以内；
- 两者加起来 47GB，恰好装进 48GB。

但这是**软隔离**——靠双方自律，不是硬件强制。vLLM 的限额是它自己遵守，程序如果有人不设限额、一把吃满，仍会把整张卡挤爆，连累 vLLM 一起 OOM。所以"人人都设限额"不是可选项，是同时能用的必要条件。

### 算力：名义同时，实际轮流

GPU 的几千个 CUDA 核心**不会被切成两半**给两个进程各用一半——同一时刻一个核心组只执行一个 kernel，多个进程靠驱动做**时间片轮转**（context switch）。

| 场景 | Qwen 速度 | 程序速度 |
|---|---|---|
| vLLM 独占 | 满速（基准 100%） | — |
| 程序独占 | — | 满速 |
| **两者同时** | 掉到约 50–70% | 掉到约 50–70% |

同时用不是"1+1=2"，而是"1+1≈1"——总算力被切成两半，两边都慢下来，但都不会崩。对 Qwen 来说就是打字变慢、首 token 延迟变高；对程序来说就是 iteration 变慢。

### 什么情况下"同时用"体验好

关键看程序那侧是不是**持续满载**：

- 适合同时：程序是轻负载、间歇跑（偶尔推理一张图、跑个小实验、调个脚本）。vLLM 大部分时间能拿到完整算力，偶发争抢几乎无感。
- 勉强同时：程序是中等负载训练。Qwen 明显变慢但还能用，适合"不赶时间"的同事。
- 不适合同时：程序是长时间满载训练（几小时跑满）。Qwen 等于半速运行，用户体验很差——这种就该走分时或加卡。

### 让"同时"更稳的几个技巧

1. **给程序设低优先级 CUDA 流**：可让 vLLM 的交互请求优先响应，减少排队感。
2. **限制 vLLM 并发**：`--max-num-seqs 4` 而不是 8，减少 Qwen 占用的算力时间片，把更多算力让给程序。
3. **关掉 vLLM 的 CUDA graph**：部分场景下 `--enforce-eager` 能减少时间片切换开销，但牺牲一点吞吐，需实测。
4. **监控**：`nvidia-smi` 看的是显存和利用率百分比，看不到"谁在抢"。靠 `watch -n 2 nvidia-smi` 看利用率是否长期贴近 100%，就够判断是否拥挤。

一句话总结：**显存可以同时分，算力只能排队分。** 48GB 装得下一份 32B 权重 + 一份中等程序，所以"同时用"在功能上成立；但单卡没有硬件切分，两边必然抢算力、各慢一半。重负载同时用等于互相拖累——这就是建议"重任务走分时、加卡"的根本原因。

## 六、跑程序的同事：自律 + 限额

- **进程级限额**：在每个人自己的代码里加上限制，避免一个人吃满。

  ```python
  import torch
  torch.cuda.set_per_process_memory_fraction(0.3)  # 最多用 30% 显存
  ```

- **开跑前先看一眼**：

  ```bash
  watch -n 2 nvidia-smi
  ```

- **约定**：大任务（训练、微调）先看显存再开，别和 vLLM 硬抢。可以做一个简单网页显示显存占用，谁要跑大任务先喊一声。

## 七、图形化模型管理工具：vLLM、Xinference 与 Open WebUI 的分工

"图形化界面管理模型"要分清两类工具——**面向使用者的聊天前端**和**面向管理员的模型管理面板**，它们不是一回事。

### 面向使用者：Open WebUI（必装）

同事真正要用的界面，负责账号登录、选模型、聊天、RAG。它接任意 OpenAI 兼容端点，vLLM 和 Xinference 都能接。

```bash
docker run -d -p 3000:8080 \
  -v open-webui:/app/backend/data \
  -e OPENAI_API_BASE_URL=http://127.0.0.1:8000/v1 \
  -e OPENAI_API_KEY=your-token \
  --name open-webui ghcr.io/open-webui/open-webui:main
```

启动后访问 `http://服务器IP:3000`。它正好补上 vLLM `--api-key` 只保护部分端点的短板。

### 面向管理员：Xinference（可选）

Xinference 是"模型管理平台"——图形化起停模型、看显存、多引擎（vLLM/SGLang/llama.cpp/Transformers 可选）、一个 API 调 LLM + Embedding + Reranker，还能感知 GPU 资源设显存上限。适合**经常切换多个模型/多种模型类型**的场景。

### 两种组合对比

| 方案 | 模型起停管理 | 多人聊天前端 | 显存限额 | 复杂度 |
|---|---|---|---|---|
| **vLLM + Open WebUI** | 命令行/systemd | Open WebUI | 启动参数 | 低（两件套） |
| **Xinference + Open WebUI** | 图形化 WebUI | Open WebUI | WebUI/参数 | 中（多一层平台） |

### 两个容易踩的误区

1. **Xinference 的 WebUI 不是同事的聊天界面**。它只是模型管理控制台，没有账号体系和聊天记录。给同事用还是要挂 Open WebUI。
2. **模型切换 ≠ 多人同时用**。Xinference 擅长"把多个模型放进来按需加载"，但 48GB 是物理显存硬约束——同时加载 32B + 70B 照样装不下。预算规则不变：同一时刻只常驻一份 32B AWQ，余量留给程序。

### 结论

- 只需固定跑一个 Qwen 给同事：**vLLM + Open WebUI 两件套**，最精简。
- 需要图形化管理、经常切换多个模型：上 **Xinference**，补上管理面板这一层；但前面仍要挂 Open WebUI 给同事用。

### Xinference 的替代方案与选型（2026-12-28 实测补充）

2026-12-28 在本机（`gpu-dev3`，CUDA 13.2）实测到 Xinference v4 的两个运维坑：
① `llama.cpp` 引擎自动安装 `xllamacpp` CUDA wheel（198.7\,MiB，来自 GitHub Release），
单连接约 290\,KB/s 需 12--15\,min；② 判定是否跳过安装靠
`<venv>/.xinference_setup_done` 的 SHA256 指纹而非已安装包，且 CUDA 可用时
`force_reinstall_xllamacpp=True` 会卸载手动预装的 wheel 重装。若不需要
「图形化按需切换多模型」，可直接用下列替代服务，避开逐模型 venv 自动安装：

| 方案（2026-12 版本） | OpenAI `/v1` | AWQ | GGUF | 48GB 单卡多人共享 | 部署成本 | 适用 |
|---|---|---|---|---|---|---|
| **vLLM**（v0.35.0） | 完整 | 原生（Marlin） | 仅树外 `vllm-gguf-plugin`，实验性 | 最强：PagedAttention、连续批处理 | 中（本机依赖已就绪） | **首选**：固定跑 qwen3.6 27B AWQ + Open WebUI |
| **SGLang**（v1.0.1） | 含 `/v1/responses`、Anthropic Messages | `awq_marlin` | `--load-format gguf` | 强：RadixAttention 前缀缓存 | 中高（参数多，v1.0 改过 CLI） | 长系统提示/多轮/Agent，且需同时兼容 GGUF 与 AWQ |
| **llama-server**（llama.cpp v1.2.0） | 完整 | 不支持 | 原生（唯一格式） | `-np N` 槽位共享总上下文 `-c` | 低（单二进制） | 纯 GGUF 路线，彻底绕开 `xllamacpp` pip wheel |
| **Ollama**（v0.40.26） | `/v1` | 不支持 | 原生 | 默认 `OLLAMA_NUM_PARALLEL=1`，调高易 OOM | 极低 | 个人单机；**不适合本场景多人共享** |
| **LocalAI**（v5.3.0） | 还兼容 Anthropic/Ollama API | 经 vLLM 后端 | 经 llama.cpp 后端 | 取决于所选后端 | 低～中（Docker + YAML） | 最接近 Xinference「多后端统一 API」定位 |

裸 vLLM 启动示例（对应本机 `qwen3.6` 27B AWQ，65535 上下文；若需给程序留显存，
按上文第四节把 `gpu-memory-utilization` 降到 0.62、上下文降到 8192--16384）：

```bash
vllm serve <qwen3.6-27B-AWQ> \
  --quantization awq \
  --max-model-len 65535 \
  --gpu-memory-utilization 0.78 \
  --max-num-seqs 4 \
  --served-model-name qwen3.6 \
  --api-key <your-token> \
  --host 0.0.0.0 --port 8000
```

**注意边界**：换框架只能摆脱 Xinference 平台层的依赖安装、JWT 和标称上下文误导，
**不能突破 65535 上下文**——那是 20.4\,GiB 权重加 KV cache 在 44.44\,GiB 单卡上的物理上限，
vLLM / SGLang / llama-server 都一样，真要 128K/256K 需换权重更小的模型或加卡。

### 如果仍需要「Web 图形化管理模型」：面板 vs 网关 vs 前端

上一节的裸 vLLM 没有图形化起停界面；且要区分三类 Web 界面，
本场景已有 New API（网关/Key/日志）与 Dify（应用层），缺的是第一类：

| 类型 | 网页里能否起停本地模型 | 代表 |
|---|---|---|
| **模型管理面板 / MaaS 平台** | 能 | GPUStack、vLLMux、LocalAI、vLLM Studio、Xinference |
| **API 网关管理台** | 不能，只管 Key/路由/预算/日志 | New API（已在用）、LiteLLM |
| **聊天前端** | 不能，只连已有端点 | Open WebUI、LibreChat、Dify |

可替代 Xinference 管理面板的方案（2026-12 核对）：

| 方案 | 引擎 | Web 起停 | 关键特点与本机适配 |
|---|---|---|---|
| **GPUStack**（v2.3，首选） | 自动匹配 vLLM / SGLang / llama.cpp / TensorRT-LLM / MindIE | Deploy Model 一键部署、起停、扩缩 | OpenAI + Anthropic API，内置 Prometheus+Grafana，中文文档齐全，一条 Docker 命令起 server（worker 需 Docker + NVIDIA Container Toolkit），支持 ModelScope 源；最像 Xinference 的完整替代 |
| **vLLMux**（社区项目） | vLLM + SGLang 可插拔，共用 router/dashboard | 状态机 `stopped→starting→ready→failed`，可直接粘贴 `vllm serve …` 命令添加模型 | **VRAM 预检防 OOM**、GPU 自动放置、崩溃自动重启、sleep 模式（vLLM L1 睡眠释放显存、秒级唤醒）、内置 Grafana；与多人抢显存场景高度契合，但需评估社区维护活跃度 |
| **LocalAI** | 73 个后端按需拉取（llama.cpp / vLLM / SGLang / MLX…），换引擎改模型配置一行 | Models / Backends 页面安装运行 | 单二进制内核 + Web UI + OpenAI/Anthropic/Ollama API，MIT；注意自研 `vllm.cpp` CUDA 镜像仅支持 Blackwell，4090D（Ada）需改用常规 vLLM / llama.cpp 后端 |
| **vLLM Studio**（Apache-2.0） | vLLM / SGLang | launch / evict，保存 recipe 复用 | 轻量，带 Web 聊天与用量分析，可选接 LiteLLM 做网关 |

推荐组合：`GPUStack`（或 `vLLMux`）管模型起停与显存，下游接已有 **New API** 做统一 Key/计费，再接 **Open WebUI / WorkBuddy / Dify**。同样不突破 65535 上下文的物理上限。

#### GPUStack 与 vLLMux 二选一（本机 44.44\,GiB 单卡）

结论：**以「替代 Xinference 的 Web 管理系统」为目标时首选 GPUStack**；仅当重点是「零迁移托管已调好的 `vllm serve` 命令 + 多人抢卡时秒级释放显存」时才反过来选 vLLMux。

- 选 **GPUStack** 的理由：完整度最贴 Xinference（一键部署/起停/扩缩与内置 Grafana，自动匹配多引擎，从 Xinference 迁移心智成本低）；内置 ModelScope 模型源与中文文档，可避开 GitHub Release 大文件下载慢的坑；正式项目持续维护，适合多人共用的工作站。代价是 server/worker 依赖 Docker + NVIDIA Container Toolkit，首次需拉镜像。
- 选 **vLLMux** 的理由：可直接粘贴现有 `vllm serve` 命令托管，零参数迁移；VRAM 预检防 OOM；vLLM L1 sleep 模式秒级释放/唤醒显存，更契合频繁与训练程序抢卡的 48GB 单卡。代价是社区项目维护活跃度需自行评估，且无内置国内模型源。
- 分层不变：面板管模型生命周期，New API 管 Key/计费，WorkBuddy / Dify 为下游；65535 上下文物理上限不因面板改变。

#### GPUStack 2.3 单机部署步骤（gpu-dev3，4090D 48GB）

**00 前置检查**（root）：
```bash
nvidia-smi                                   # 驱动可见、显存余量
docker --version
docker info 2>/dev/null | grep -qi nvidia && echo "NCT OK" || echo "NCT 未配置"
```
- 驱动需支持 CUDA 12.8+；NVIDIA Container Toolkit 推荐 apt 安装（官方 1.20.3-1，见 `AI/Ollama/1_安装.md` 的 apt 源配置）：
  ```bash
  export NVIDIA_CONTAINER_TOOLKIT_VERSION=1.20.3-1
  apt-get install -y \
    nvidia-container-toolkit=${NVIDIA_CONTAINER_TOOLKIT_VERSION} \
    nvidia-container-toolkit-base=${NVIDIA_CONTAINER_TOOLKIT_VERSION} \
    libnvidia-container-tools=${NVIDIA_CONTAINER_TOOLKIT_VERSION} \
    libnvidia-container1=${NVIDIA_CONTAINER_TOOLKIT_VERSION}
  nvidia-ctk runtime configure --runtime=docker && systemctl restart docker
  docker info 2>/dev/null | grep -qi nvidia && echo "NCT OK" || echo "NCT 未配置"
  docker run --rm --runtime=nvidia --gpus all ubuntu nvidia-smi
  ```
  2026-12-29 本机实测：驱动 620.73.04 / CUDA UMD 13.5、Docker 29.1.3、80 端口空闲、NTP active，仅 NCT 未配置；80 空闲时可直接用官方默认 `-p 80:80`，无需改 8080。

- **NCT 已 OK 但拉镜像失败（2026-12-29 实测）**：`nvidia-ctk runtime configure --runtime=docker` 后 `docker info` 已显示 `NCT OK`，但 `docker run --rm --runtime=nvidia --gpus all ubuntu nvidia-smi` 报 `lookup registry-1.docker.io on 127.0.0.53:53: server misbehaving`。这是 systemd-resolved 上游 DNS / Docker Hub 不可达，与 NCT 无关。
  - 快速验证 GPU 容器链路（不改配置）：`docker pull docker.1ms.run/library/ubuntu:latest && docker tag docker.1ms.run/library/ubuntu:latest ubuntu:latest`，再跑原来的 `docker run`；能看到 4090D 即通过。
  - 持久化镜像加速：**必须先 `cat /etc/docker/daemon.json` 确认 `runtimes.nvidia` 存在，再用脚本合并，勿用 `cat >` 覆盖**（否则 NCT 丢失）：
    ```bash
    python3 - <<'EOF'
    import json
    p = '/etc/docker/daemon.json'
    d = json.load(open(p))
    d['registry-mirrors'] = [
      'https://docker.1ms.run',
      'https://docker.xuanyuan.me',
      'https://docker.m.daocloud.io'
    ]
    json.dump(d, open(p, 'w'), indent=2)
    EOF
    systemctl daemon-reload && systemctl restart docker
    docker info | grep -A4 "Registry Mirrors"
    docker info 2>/dev/null | grep -qi nvidia && echo "NCT OK" || echo "NCT 未配置"
    ```
    USTC / TUNA / 网易云 `hub-mirror.c.163.com` 等旧公共源 2026 年已停用，不要配置。
  - 若 mirror 域名也解析失败：`getent hosts registry-1.docker.io` 测通断，在 `/etc/systemd/resolved.conf.d/dns.conf` 写 `[Resolve]` + `DNS=223.5.5.5 114.114.114.114`，`systemctl restart systemd-resolved`。
  - `registry-mirrors` 只作用于 `docker.io`；GPUStack 拉 vLLM 等后端还会用 `quay.io`，需配 `--system-default-container-registry quay.io` 或给 Docker daemon 配 `HTTPS_PROXY`。
- 安装并启用 NTP 保证时钟同步（`timedatectl status` 确认；官方文档明确要求，多节点时尤其关键）。
- 释放 80 端口（`ss -lntp | grep ':80 '`）；冲突则把 GPUStack 端口改 8080。
- 部署前停掉旧 Xinference，避免同卡抢显存（两个服务同时抢会直接 OOM）。
- 放行端口：TCP 8080、10150、10151、40000--40063、41000--41999（distributed vLLM/Ray）；启用 TLS 另开 443，指标端口 10161。

**01 启动 server**（v2 单容器，server 与 worker 同镜像）：
```bash
docker run -d --name gpustack --restart unless-stopped \
  -p 8080:80 -p 10150:10150 -p 10151:10151 \
  -p 40000-40063:40000-40063 -p 41000-41999:41000-41999 \
  --volume /data/gpustack:/var/lib/gpustack gpustack/gpustack:latest
docker logs -f gpustack
docker exec -it gpustack cat /var/lib/gpustack/initial_admin_password
```

- **数据目录必须保留**：`/var/lib/gpustack` 存内嵌 PostgreSQL（集群/用户/API Key/部署记录）、`initial_admin_password`、`token`、模型与编译缓存（`/var/lib/gpustack/cache`）、日志；删容器不丢，删卷或清空目录等于重装。推荐 bind mount 到 `/data/gpustack`（先 `mkdir -p /data/gpustack` 并确保可写，`df -h /data` 留足 150--200GB），便于备份扩容；若已用命名卷 `gpustack-data` 起过并有数据，先 `docker stop gpustack`，再 `cp -a /var/lib/docker/volumes/gpustack-data/_data/. /data/gpustack/` 迁移，不要直接换路径。
**2026-12-29 gpu-dev3 实测：Docker Hub 公共 mirror 拉 `gpustack/gpustack:latest` 很慢（冷门镜像回源慢）。优先用 GPUStack 官方镜像选择器的「国内镜像源」华为云 SWR**，核心镜像、推理后端 `runner`、`runtime:pause`、`benchmark-runner` 全在同一仓库，且通过 `--system-default-container-registry` 让后续所有后端镜像都走国内源：
```bash
docker pull --platform linux/amd64 swr.cn-south-1.myhuaweicloud.com/gpustack/gpustack:v2.3.2
docker run -d --name gpustack --restart unless-stopped \
  -p 80:80 \
  --volume /data/gpustack:/var/lib/gpustack \
  swr.cn-south-1.myhuaweicloud.com/gpustack/gpustack:v2.3.2 \
  --system-default-container-registry swr.cn-south-1.myhuaweicloud.com
```
2026-12-29 核对最新稳定版为 **v2.3.2**（GitHub Release 2026-12-25）；版本以 `https://docs.gpustack.ai/latest/zh/image-selector` 切「国内镜像源」后的清单为准，建议固定版本，若国内源某版本标签未同步则改用 `:latest`（官方选择器示例即 `:latest`）。同系列升级只需停删容器、备份 `/data/gpustack` 后用新标签重跑，数据不动。拉不到 Docker Hub 时的另一个官方备选是 `quay.io/gpustack/gpustack` + `--system-default-container-registry quay.io`。
浏览器 `http://<gpu-dev3 IP>:8080`，`admin` + 初始密码登录并改密码。Workers/Clusters 页确认本机 4090D 被识别；若未自动纳管，用 `docker exec gpustack cat /var/lib/gpustack/token` 的 token 按页面注册命令添加 worker。

**02 部署模型**：Model Catalog 模型源切 **ModelScope**；选 `qwen3.6` 27B AWQ（或填仓库 ID）；后端选 **vLLM**（AMD64 Linux）；参数按实测稳态填 `max_model_len=65535`、`gpu-memory-utilization=0.78`（与训练共存 0.62）、`max_num_seqs=4`、服务名 `qwen3.6`。Deployments 页等 `pending→running`（首次从 ModelScope 拉约 20.4 GiB 权重）。

- **常见拒单（2026-12-29 gpu-dev3 实测）**：部署 `qwen3.8-27b` 选 **BF16** 时，页面报 `Unable to find a schedulable worker for the model. - Matched 1 worker by cluster selector. - The model requires approximately 64.1 GiB of VRAM. - With --gpu-memory-utilization=0.9, all GPUs combined need to provide at least 71.22 GiB of total VRAM...`。这是显存物理上限：单卡 46068 MiB ≈ 44.99 GiB，BF16 27B 权重约 54 GiB + KV cache 共约 64.1 GiB，71.22 GiB = 64.1 ÷ 0.9。**调低 `gpu-memory-utilization` 救不了**（只会抬高所需总显存门槛），必须换**量化权重**。

- **Qwen4-35B-A3B 拒单（2026-12-31 实测）**：在 GPUStack 填 `Qwen/Qwen4-35B-A3B`（BF16 原版，主干约 72.7 GiB、磁盘 113.7 GB）时，报 `Unable to find a schedulable worker for the model. - The model requires approximately 83.23 GiB of VRAM and 38.15 GiB of RAM. - 38.15 GiB of lookup tables excluded from VRAM and counted as host RAM.`，**不要点「仍然提交」**。原因同上：83.23 GiB 远超单卡 44.99 GiB，38.15 GiB 是 BF16 的 n-gram/PLE 查找表被排到主机内存。可用路径有三条：
  1. **vLLM 路线（吞吐优先）**：仓库 ID 改 `Qwen/Qwen4-35B-A3B-FP8`（磁盘 60.2 GB，主干约 39.7 GB，PLE 表 20.5 GB 放主机内存，需主机内存 ≥24 GiB）；后端版本必须选自定义镜像 `vllm/vllm-openai:qwen4`（内置 runner 不识别 `Qwen4MoeForConditionalGeneration`；国内拉不动时用 `docker.m.daocloud.io/vllm/vllm-openai:qwen4`）。在「推理后端 → 添加自定义后端」里，镜像名称填上述地址，**执行入口（如有该栏）填 `vllm serve`**，「执行命令」必填，填：
     ```text
     {{model_path}} --host {{worker_ip}} --port {{port}} --served-model-name {{model_name}} --dtype auto --max-model-len 32768 --gpu-memory-utilization 0.92 --kv-cache-dtype nvfp4 --enable-auto-tool-choice --tool-call-parser qwen4 --reasoning-parser qwen4 --trust-remote-code
     ```
     GPUStack 会自动替换 `{{model_path}}`、`{{worker_ip}}`、`{{port}}`、`{{model_name}}` 四个占位符，替换后按 POSIX 规则拆词，**不要写 shell 运算符或带引号的 JSON 参数**。自定义后端名称须以 `-custom` 结尾；若页面没有「执行入口」栏，把命令开头补上 `vllm serve`。48GB 实测占用约 46.7 GB、单流 123--128 tok/s；本机可用 46068 MiB 比实测卡的 49140 MiB 少约 3 GiB，若启动 OOM 依次把 `max-model-len` 降到 16384、`gpu-memory-utilization` 降到 0.88，仍失败再加 `--enforce-eager`。
  2. **llama.cpp 路线（省显存 / 长上下文优先，2026-12-31 选定）**：
     - **启用后端**：GPUStack v2.1+ 左侧「推理后端」→「添加后端」→ 选「社区（Community）」→ 启用 `llama.cpp`（cuda 版，v2.0 起已移除内置 llama-box）。若社区市场不可见，改用 YAML 模式添加自定义后端：
       ```yaml
       backend_name: llama.cpp-custom
       default_run_command: '-m {{model_path}} --host 0.0.0.0 --port {{port}} --alias {{model_name}} --jinja'
       version_configs:
         v1-cuda:
           image_name: ghcr.io/ggml-org/llama.cpp:server-cuda
           custom_framework: cuda
       default_version: v1-cuda
       ```
       镜像 `ghcr.io/ggml-org/llama.cpp:server-cuda` 的 ENTRYPOINT 已是 `llama-server`，故 `run_command` 不含可执行程序（社区版已配好，无需改）。
     - **选模型（官方权重清单，2026-12-31 核对）**：Qwen 官方组织名下（`Qwen/...`）只发布两个 safetensors 仓库，**没有官方 GGUF**：`Qwen/Qwen4-35B-A3B`（BF16，113.68 GB）和 `Qwen/Qwen4-35B-A3B-FP8`（FP8，60.20 GB，ModelScope 与 HF 同步）。随官方发布博文一同提供的 GGUF 是 llama.cpp 官方组织仓库 **`ggml-org/Qwen4-35B-A3B-GGUF`**（官方 Day-0 支持，提供 `Q2_K` / `Q4_K` / `Q4_K_M` / `Q8_0`，另有独立 `mmproj` 视觉投影器与 MTP 附属文件），这是最贴近「官方版本」的 GGUF 选择；`unsloth/Qwen4-35B-A3B-GGUF`（21 档 Dynamic 量化）、`lmstudio-community/Qwen4-35B-A3B-GGUF` 与 Ollama 官方库 `qwen4:35b-a3b-q4_K_M` 属生态量化版。
     - **GPUStack 操作**：「Deploy Model」→ 模型源选 **Hugging Face** → 勾选 GGUF → 搜 `ggml-org/Qwen4-35B-A3B-GGUF` → 选 **`Q4_K_M`**（如拉不动，配 `HF_ENDPOINT=https://hf-mirror.com` 或用 GitCode 镜像 `gitcode.com/hf_mirrors/ggml-org/Qwen4-35B-A3B-GGUF` 走本地路径部署）。ModelScope 上 `Qwen/Qwen4-35B-A3B` 官方仓库只有 safetensors，勾选 GGUF 搜不到。
     - **后端参数**（高级 → 后端参数）：`-c 32768 -ctk q8_0 -ctv q8_0 -fa on -ngl 99 --jinja`；跑通后可把 `-c` 上调到 131072。Qwen4 是 40 层中仅 10 层保留 KV 的稀疏结构，bf16 KV 约 20 KiB/token（32K 约 0.6 GiB、100K 约 1.95 GiB），KV 量化到 q8_0 后约减半，100K 上下文可轻松容纳。
     - **显存口径**：`ggml-org` 的 `Q4_K_M` 磁盘约 32.9--36.0 GB（含默认懒加载的 n-gram 表），常驻内存/显存约 **21.9 GB**（32K 另加不到 1 GB KV），48GB 卡余量 15+ GB；`unsloth` 的 `UD-Q4_K_M` 主分片约 23.7--24.5 GB + 11.5 GB n-gram 表按需从盘读，口径一致。不要把约 36 GB 的磁盘总大小误当成显存需求。1M 满上下文 + bf16 KV 需约 45.6 GB，属极限档，建议先用 32K/128K 跑通再上调。
  3. **换本卡已验证的模型**：`Qwen/Qwen3.5-9B`（BF16，util 0.65）或 `Qwen/Qwen3.5-27B-FP8`（util 0.85），见下方场景化推荐。

- **「精度」栏灰显是设计如此，不是可改参数**：GPUStack 的精度由权重文件本身决定，Catalog 每条 spec 写死了 `quantization` 与权重仓库；从 Catalog 的 BF16 卡片进，表单只会灰显 BF16。
- 正确路径：`Deployments → Deploy Model → 下拉选 ModelScope`（不要从 Catalog 卡片进）→ 搜量化仓库 ID；或先 `Model Files → Add Model File → ModelScope` 预下载再点 `Deploy`。
- `Qwen3.8-27B` 可用量化仓库（ModelScope）：`YanfeiSong/Qwen3.8-27B-AWQ`（AutoAWQ 4bit，20.371 GiB，模型卡验证环境 SGLang；vLLM 必要时加 `--quantization awq`）、`cyankiwi/Qwen3.8-27B-AWQ-INT4`（社区）。
- **只用官方权重时的选择（2026-12-29 API 核对）**：Qwen 官方在 ModelScope 只发布了 `Qwen/Qwen3.8-27B`（BF16，51.77 GiB）和 `Qwen/Qwen3.8-27B-FP8`（FP8，28.77 GB ≈ 26.8 GiB）两个 27B 权重，**没有官方 AWQ/Int4**。GPUStack 部署页显示「该模型大约需要占用 40.49 GiB 显存」是按默认 `gpu-memory-utilization=0.9` 算的预算上限（44.99×0.9=40.49），并非权重大小。要给其他项目留显存，在 **「高级」→「后端参数（Backend Parameters）」→「+ 添加参数」** 逐条填 `--gpu-memory-utilization=...`、`--max-model-len=16384`、`--max-num-seqs=4`（官方支持等号/空格/拆两行三种写法，改参数需重建实例生效）。注意「性能」页只有「启用扩展 KV 缓存」「启用推测解码」等开关，**不含** `gpu-memory-utilization`。

**关键坑（2026-12-29 gpu-dev3 实测）：`--gpu-memory-utilization` 是调度器的分母，调低反而抬高门槛**。调度判据为 `模型估算需求 ÷ gpu-memory-utilization ≤ 单卡总显存`，与 BF16 拒单 `64.1÷0.9=71.22 GiB` 同源。FP8 27B 的模型估算需求为 **36.5 GiB**，填 `0.7` 时报 `all GPUs combined need to provide at least 52.14 GiB of total VRAM`（36.5÷0.7）被拒；`0.9` 时 36.5÷0.9=40.49 GiB 才通过。可用区间：`0.85`（门槛 42.94 GiB，vLLM 预算 38.24 GiB，留约 6.7 GiB）推荐，`0.82`（门槛 44.51 GiB，留约 8.1 GiB）为极限，**低于 0.82 直接拒单**。因此官方 FP8 27B 在这张卡上最多只能留 7~8 GiB；想留 13~15 GiB 必须换更小模型（如 `Qwen3-32B-AWQ` 配 `0.65`）。最终以 `nvidia-smi` 实测为准。
- 27B AWQ 约 20.4 GiB，配 `gpu-memory-utilization=0.78` 余量约 14.6 GiB 给 KV cache；要跑 BF16 27B 需 ≥2 张 48GB 卡做张量并行（TP=2，合计 ~90 GiB）。
- **换其他官方模型以留显存（2026-12-29 ModelScope API 实测权重大小）**：Qwen3.8 系列官方只有 27B（BF16 51.77 GiB / FP8 28.77 GiB），无更小尺寸；要官方 AWQ 须换到 Qwen3 系列：`Qwen/Qwen3-32B-AWQ`（18.01 GiB，**首选**，配 `--gpu-memory-utilization=0.65` 留约 15.7 GiB 给其他项目）、`Qwen/Qwen3-14B-AWQ`（9.31 GiB，util 0.50--0.55 留 20--22.5 GiB；**纯文本无视觉**，Qwen3.5 全系也没有 14B，故写手册+偶尔看图场景不推荐替换 9B）、`Qwen/Qwen3-8B-AWQ`（5.69 GiB，util 0.45 留约 24.7 GiB）。这些 `--` 参数统一填在「高级 → 后端参数」，`max-model-len` 建议 16384、`max-num-seqs=2--4`；服务名保持 `qwen3.6` 可避免 WorkBuddy / New API 改模型名。取舍：3.8-27B 是新代多模态、编程与 agent 更强，32B-AWQ 是上代纯文本，按是否需视觉/3.8 能力决定。

- **场景化推荐：「写项目手册 + 偶尔看图 + 留显存 + 官方权重」（2026-12-29 ModelScope 模型卡核对）**：不必上 27B，**`Qwen/Qwen3.5-9B`**（18.00 GiB BF16，原生统一视觉语言模型，官方称 reasoning/coding/agents/视觉理解超越 Qwen3-VL 系列，262K 原生上下文、201 语言、兼容 vLLM/SGLang）一模型兼顾中文长文写作与截图/图表识别；后端参数填 `--gpu-memory-utilization=0.65`、`--max-model-len=32768`、`--max-num-seqs=4`、`--reasoning-parser=qwen3`、`--enable-auto-tool-choice`、`--tool-call-parser=qwen3_coder`，预算约 29.2 GiB、留约 15.7 GiB。更省显存或重度 OCR 选 **`Qwen/Qwen3-VL-8B-Instruct-FP8`**（9.88 GiB 官方 FP8，32 语言 OCR、OCRBench 89.6 / DocVQA 96.1），配 util 0.50 留约 22 GiB，但文本写作弱一档。`OpenGVLab/InternVL3_5-8B-Instruct`（15.89 GiB）文档图表解析分高但中文写作与 vLLM 生态弱；`Qwen/Qwen3-32B-AWQ` 写作强但无视觉。

**03 对外 API**：OpenAI 兼容端点在 `/v1` → WorkBuddy 自定义模型 Base URL 填 `http://<gpu-dev3 IP>:80/v1`（本机 `-p 80:80`，结尾只到 `/v1`，不要带 `/chat/completions`），API Key 在 UI 左侧「API Keys」生成 `sk-...`（不是登录密码），模型名必须与部署时的**服务名**完全一致（用 `/v1/models` 列出核对）。经 New API 中转则新增 OpenAI 类型渠道填同样 Base URL + Key + 模型名。自测：
```bash
export GPUSTACK_API_KEY=<key>
curl http://127.0.0.1:8080/v1/chat/completions -H "Content-Type: application/json" \
  -H "Authorization: Bearer $GPUSTACK_API_KEY" \
  -d '{"model":"qwen3.6","messages":[{"role":"user","content":"hi"}],"max_tokens":32}'
```
返回 200 带 `choices` 即服务端 OK；不再有 `xllamacpp` wheel、`.xinference_setup_done` 指纹与 JWT 问题。

**连接失败排查（GPUStack 链路四段：容器 → 实例 → 鉴权 → 端口）**：
- 现象按位置分：浏览器打不开 `http://<IP>` → 端口映射/防火墙（容器是 `-p 80:80`，不是 8080）；curl `401` → Key 没建/填错（要用 UI 生成的 `sk-...`，不是 admin 密码）；`404/model not found` → 模型名与服务名不一致；`Connection refused` → 模型实例未 running。
- 只看到 `gpustack` 一个容器不等于模型在跑：**每个模型实例是独立容器**（`docker ps` 中名字带模型名+随机后缀）。若 `docker ps` 只有 gpustack，说明部署未成功，回 Deployments 页看实例状态与日志。
- 一条命令定位：`docker ps --format '{{.Names}}\t{{.Ports}}\t{{.Status}}'` + `curl -s -i http://127.0.0.1/v1/models -H "Authorization: Bearer <你的Key>" | head -20`，可同时确认实例、端口映射与 Key 鉴权。
- **连上了但返回 400：`"auto" tool choice requires --enable-auto-tool-choice and --tool-call-parser to be set`**（2026-12-29 gpu-dev3 实测，WorkBuddy 客户端触发）。这是 vLLM 的硬校验：工具调用需要服务端显式开解析器，WorkBuddy 发请求带 `tool_choice: "auto"` 时若服务端没配就 400。解法：GPUStack 编辑模型 →「高级 → 后端参数」加 `--enable-auto-tool-choice` 和 `--tool-call-parser=qwen3_coder`（Qwen3.5 官方写法，SGLang 同）；Qwen3-VL 用 `hermes` 或 `qwen3_coder`，Qwen3 系列用 `hermes`。另加 `--reasoning-parser=qwen3` 让思考内容正常分离。**改后端参数需删除并重建实例才生效**。验证：带 `tools` 请求应返回 `tool_calls` 而非 400。
- **连上了但返回 400：上下文长度超限**（2026-12-29 实测，WorkBuddy 报「自定义模型出现错误，请稍后重试或切换模型」）：
  ```
  400 This model's maximum context length is 32768 tokens. However, your prompt contains
  at least 32769 input tokens, which exceeds this limit even without any output tokens.
  Please reduce the length of the input prompt. (parameter=input_tokens, value=32769)
  ```
  含义：输入 prompt（含系统提示、工具定义、历史对话、附件）已 ≥ 32769 token，超过当前实例 `--max-model-len=32768` 的上限；`exceeds this limit **even without any output tokens**` 说明给输出留 0 token 都放不下，与 `max_tokens` 无关。常见触发：WorkBuddy 带全套工具定义 + 长对话历史 + 项目上下文一次性发送，单轮就能顶到 3 万多 token。
  - **先确认现网上限**：`curl -s http://127.0.0.1/v1/models -H "Authorization: Bearer <Key>"` 看返回的 `max_model_len`，或 GPUStack 实例详情；与报错里的 `maximum context length is 32768` 对上即证实是参数设的，不是模型硬件上限（Qwen3.5-9B 原生 262K）。
  - **方案 A（推荐，不动服务）**：精简输入——新建会话（不带长历史）、关闭/减少挂载的工具与知识库、少贴超大附件与整段日志、只贴关键片段。
  - **方案 B（调大参数）**：GPUStack 编辑模型 →「高级 → 后端参数」把 `--max-model-len` 从 `32768` 调到 `40960`（最省）或 `65536`（成倍留余量）；**改后端参数需删除并重建实例才生效**。代价是 KV cache 变大、显存余量变小：9B BF16 下 `--max-model-len=65536` 会多占约 2.5--3 GiB KV cache（按 util 0.65 仍大致放得下，但给程序的余量随之缩水），以 `nvidia-smi` 实测和启动日志 `KV cache size` 为准；若启动报 OOM/`The model's max seq len exceeds the maximum number of tokens that can be stored in KV cache`，就回退到 40960 或同步调低 `--gpu-memory-utilization` 的取舍。**注意 65536 不要超过训练/程序需要的余量底线**，与第七节「留显存」目标冲突时优先方案 A。
  - **方案 C（WorkBuddy 侧兜底）**：在 WorkBuddy 里换一个上下文更小的会话/模型，或把该自定义模型的「最大上下文」配置调成与 `max-model-len` 一致，避免客户端按更大值乐观截断。

## 八、冲突多了再上调度（可选）

如果同事多、抢得厉害，可以上轻量调度：

- **单节点 Slurm**：把 GPU 作为资源排队，程序作业走 `sbatch`；vLLM 作为常驻服务不受调度。这是单卡场景最实用的方案。
- **K8s + device plugin time-slicing**：单卡场景收益不大，团队小于 10 人不建议。

## 九、分时独占：能跑，但团队里通常不现实

### 原理

停掉常驻 vLLM → 释放约 30GB 显存 → 独占跑大任务 → 结束后重启服务。

```bash
# 思路示意，不建议日常使用
sudo systemctl stop vllm
python train.py          # 或 70B 全精度推理
sudo systemctl start vllm
```

### 为什么通常不现实

1. **服务中断**：所有 Qwen 用户同时失去服务，必须提前公告。
2. **协调成本**：要找所有人都不用的时间窗，往往只能排到半夜或周末。
3. **权限问题**：停起系统服务需要 sudo，不能人人给；给了就失去管控。
4. **状态丢失**：vLLM 重启后 KV cache 清空，正在进行的对话全部中断。
5. **可靠性差**：忘了重启、重启失败、两人同时抢，都会出问题。

### 什么时候才用

只在偶尔需要跑 70B FP16 / 长上下文 / 大模型微调，且现有 48GB 无论如何塞不下时，作为**应急手段**。如果一定要做，必须：提前公告、约定时间窗、指定负责人执行、结束后验证服务恢复。

### 更现实的替代（按优先级）

1. **把模型降到能常驻的规格**：用 32B AWQ 代替 70B，大任务拆小。
2. **大训练任务排到非工作时间**：用 cron + 锁文件自动在夜间切换，减少人工协调；但仍要接受服务中断。
3. **申请第二张卡或另配一台机器**：一劳永逸。这台 48GB 卡的定位是"高吞吐推理 + 中小规模实验"，超大任务本就不该压在它身上。

## 十、硬提醒

- **48GB 改装卡 + 7×24 多人用**：无 ECC、显存温度难读，务必盯温度和 `nvidia-smi` 的显存报错，长期满载建议降一点功耗墙。
- **别让任何人升级驱动**：驱动升级后 vLLM/CUDA 版本要重新对齐，整个服务可能起不来。
- **API 只监听内网**：绑内网 IP 或走 Nginx 反代，不要暴露公网。
- **模型统一放只读目录**：避免每人一份权重，把 48GB 变成 20GB×N 的磁盘灾难。

## 十一、相关文档

- `硬件/GPU/GPU.tex`：4090D 验机步骤（设备 ID、SM 数量、满显存测试）、显存与带宽选型框架。
- `AI/vLLM/`：vLLM 安装与使用基础。
- `AI/Ollama/`：Ollama 单机使用（适合个人，不适合本场景的多人共享）。
- `HPC/集群部署方案/集群部署方案.tex`：从单卡过渡到多机集群的完整方案。
