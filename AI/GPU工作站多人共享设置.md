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
| Qwen3-30B-A3B-AWQ（MoE） | 约 18GB | 激活参数少，速度快 |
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
