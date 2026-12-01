# GPU

[TOC]

## Nvidia

Ollama 支持计算能力为 5.0+ 的 Nvidia GPU。

检查您的计算兼容性，查看您的卡是否受支持： https://developer.nvidia.com/cuda-gpus

| 计算能力 | Family              | 卡                                                           |
| -------- | ------------------- | ------------------------------------------------------------ |
| 9.0      | NVIDIA              | `H200` 、`H100`                                              |
| 8.9      | GeForce RTX 40xx    | `RTX 4090` 、`RTX 4080 SUPER` 、`RTX 4080`、 `RTX 4070 Ti SUPER`、 `RTX 4070 Ti`、 `RTX 4070 SUPER`、 `RTX 4070`、 `RTX 4060 Ti`、 `RTX 4060` |
|          | NVIDIA Professional | `L4`、 `L40` 、`RTX 6000`                                    |
| 8.6      | GeForce RTX 30xx    | `RTX 3090 Ti` `RTX 3090` `RTX 3080 Ti` `RTX 3080` `RTX 3070 Ti` `RTX 3070` `RTX 3060 Ti` `RTX 3060` `RTX 3050 Ti` `RTX 3050` |
|          | NVIDIA Professional | `A40` `RTX A6000` `RTX A5000` `RTX A4000` `RTX A3000` `RTX A2000` `A10` `A16` `A2` |
| 8.0      | NVIDIA              | `A100` `A30`                                                 |
| 7.5      | GeForce GTX/RTX     | `GTX 1650 Ti` `TITAN RTX` `RTX 2080 Ti` `RTX 2080` `RTX 2070` `RTX 2060` |
|          | NVIDIA Professional | `T4` `RTX 5000` `RTX 4000` `RTX 3000` `T2000` `T1200` `T1000` `T600` `T500` |
|          | Quadro              | `RTX 8000` `RTX 6000` `RTX 5000` `RTX 4000`                  |
| 7.0      | NVIDIA              | `TITAN V` `V100` `Quadro GV100`                              |
| 6.1      | NVIDIA TITAN        | `TITAN Xp` `TITAN X`                                         |
|          | GeForce GTX         | `GTX 1080 Ti` `GTX 1080` `GTX 1070 Ti` `GTX 1070` `GTX 1060` `GTX 1050 Ti` `GTX 1050` |
|          | Quadro              | `P6000` `P5200` `P4200` `P3200` `P5000` `P4000` `P3000` `P2200` `P2000` `P1000` `P620` `P600` `P500` `P520` |
|          | Tesla               | `P40` `P4`                                                   |
| 6.0      | NVIDIA              | `Tesla P100` `Quadro GP100`                                  |
| 5.2      | GeForce GTX         | `GTX TITAN X` `GTX 980 Ti` `GTX 980` `GTX 970` `GTX 960` `GTX 950` |
|          | Quadro              | `M6000 24GB` `M6000` `M5000` `M5500M` `M4000` `M2200` `M2000` `M620` |
|          | Tesla               | `M60` `M40`                                                  |
| 5.0      | GeForce GTX         | `GTX 750 Ti` `GTX 750` `NVS 810`                             |
|          | Quadro              | `K2200` `K1200` `K620` `M1200` `M520` `M5000M` `M4000M` `M3000M` `M2000M` `M1000M` `K620M` `M600M` `M500M` |

有关在本地构建以支持较旧的 GPU 的信息，请参阅 [developer.md](https://github.com/ollama/ollama/blob/main/docs/development.md#linux-cuda-nvidia)

### GPU 选择

If you have multiple NVIDIA GPUs in your system and want to limit Ollama to use a subset, you can set `CUDA_VISIBLE_DEVICES` to a comma separated list of GPUs. Numeric IDs may be used, however ordering may vary, so UUIDs are more reliable. You can discover the UUID of your GPUs by running `nvidia-smi -L` If you want to ignore the GPUs and force CPU usage, use an invalid GPU ID (e.g., "-1")
如果系统中有多个 NVIDIA GPU，并且希望限制 Ollama 使用子集，则可以将 `CUDA_VISIBLE_DEVICES` 设置为逗号分隔的 GPU 列表。可以使用数字 ID，但顺序可能会有所不同，因此 UUID 更可靠。您可以通过运行 `nvidia-smi -L` 来发现 GPU 的 UUID。如果您想忽略 GPU 并强制使用 CPU，请使用无效的 GPU ID（例如，“-1”）

### Linux 挂起恢复

On linux, after a suspend/resume cycle, sometimes Ollama will fail to discover your NVIDIA GPU, and fallback to running on the CPU.  You can workaround this driver bug by reloading the NVIDIA UVM driver with `sudo rmmod nvidia_uvm && sudo modprobe nvidia_uvm`
在 Linux 上，在暂停/恢复周期后，有时 Ollama 将无法发现您的 NVIDIA GPU，并回退到在 CPU 上运行。您可以通过使用 `sudo rmmod nvidia_uvm && sudo modprobe nvidia_uvm` 

## AMD Radeon

Ollama 支持以下 AMD GPU：

### Linux 支持

| Family         | Cards and accelerators                                       |
| -------------- | ------------------------------------------------------------ |
| AMD Radeon RX  | `7900 XTX` `7900 XT` `7900 GRE` `7800 XT` `7700 XT` `7600 XT` `7600` `6950 XT` `6900 XTX` `6900XT` `6800 XT` `6800` `Vega 64` `Vega 56` |
| AMD Radeon PRO | `W7900` `W7800` `W7700` `W7600` `W7500` `W6900X` `W6800X Duo` `W6800X` `W6800` `V620` `V420` `V340` `V320` `Vega II Duo` `Vega II` `VII` `SSG` |
| AMD Instinct   | `MI300X` `MI300A` `MI300` `MI250X` `MI250` `MI210` `MI200` `MI100` `MI60` `MI50` |

### Windows 支持

With ROCm v6.1, the following GPUs are supported on Windows.
在 ROCm v6.1 中，Windows 支持以下 GPU。

| Family         | Cards and accelerators                                       |
| -------------- | ------------------------------------------------------------ |
| AMD Radeon RX  | `7900 XTX` `7900 XT` `7900 GRE` `7800 XT` `7700 XT` `7600 XT` `7600` `6950 XT` `6900 XTX` `6900XT` `6800 XT` `6800` |
| AMD Radeon PRO | `W7900` `W7800` `W7700` `W7600` `W7500` `W6900X` `W6800X Duo` `W6800X` `W6800` `V620` |

### Linux 上的覆盖

In some cases you can force the system to try to use a similar LLVM target that is close.  For example The Radeon RX 5400 is `gfx1034` (also known as 10.3.4) however, ROCm does not currently support this target. The closest support is `gfx1030`.  You can use the environment variable `HSA_OVERRIDE_GFX_VERSION` with `x.y.z` syntax.  So for example, to force the system to run on the RX 5400, you would set `HSA_OVERRIDE_GFX_VERSION="10.3.0"` as an environment variable for the server.  If you have an unsupported AMD GPU you can experiment using the list of supported types below.
Ollama 利用 AMD ROCm 库，该库并不支持所有 AMD GPU。在某些情况下，可以强制系统尝试使用接近的类似 LLVM 目标。例如，Radeon RX 5400 是 `gfx1034`（也称为 10.3.4） 但是，ROCm 目前不支持此目标。最近的支持是 `gfx1030` 的。您可以将环境变量`HSA_OVERRIDE_GFX_VERSION`与 `x.y.z` 语法。因此，例如，要强制系统在 RX 5400 上运行，您可以设置为 `HSA_OVERRIDE_GFX_VERSION="10.3.0"` 服务器的环境变量。如果您的 AMD GPU 不受支持，则可以使用下面的支持类型列表进行试验。

If you have multiple GPUs with different GFX versions, append the numeric device number to the environment variable to set them individually.  For example, `HSA_OVERRIDE_GFX_VERSION_0=10.3.0` and  `HSA_OVERRIDE_GFX_VERSION_1=11.0.0`
如果您有多个具有不同 GFX 版本的 GPU，请附加数字设备 number 添加到环境变量中以单独设置它们。 例如 `HSA_OVERRIDE_GFX_VERSION_0=10.3.0` 和 `HSA_OVERRIDE_GFX_VERSION_1=11.0.0` 

At this time, the known supported GPU types on linux are the following LLVM Targets. This table shows some example GPUs that map to these LLVM targets:
目前，Linux 上已知支持的 GPU 类型是以下 LLVM 目标。下表显示了映射到这些 LLVM 目标的一些示例 GPU：

| **LLVM Target** | **GPU 示例**          |
| --------------- | --------------------- |
| gfx900          | Radeon RX Vega 56     |
| gfx906          | Radeon Instinct MI50  |
| gfx908          | Radeon Instinct MI100 |
| gfx90a          | Radeon Instinct MI210 |
| gfx940          | Radeon Instinct MI300 |
| gfx941          |                       |
| gfx942          |                       |
| gfx1030         | Radeon PRO V620       |
| gfx1100         | Radeon PRO W7900      |
| gfx1101         | Radeon PRO W7700      |
| gfx1102         | Radeon RX 7600        |

AMD 正在努力增强 ROCm v6，以便在未来的版本中扩大对 GPU 系列的支持，这应该会增加对更多 GPU 的支持。

### GPU 选择

If you have multiple AMD GPUs in your system and want to limit Ollama to use a subset, you can set `ROCR_VISIBLE_DEVICES` to a comma separated list of GPUs. You can see the list of devices with `rocminfo`.  If you want to ignore the GPUs and force CPU usage, use an invalid GPU ID (e.g., "-1").  When available, use the `Uuid` to uniquely identify the device instead of numeric value.
如果您的系统中有多个 AMD GPU，并且希望限制 Ollama 使用子集，则可以将 `ROCR_VISIBLE_DEVICES` 设置为逗号分隔的 GPU 列表。您可以使用 `rocminfo` 查看设备列表。 如果要忽略 GPU 并强制使用 CPU 时，请使用无效的 GPU ID（例如，“-1”）。 如果可用，请使用 `Uuid` 来唯一标识设备，而不是数值。

### 容器权限

On the host system you can run `sudo setsebool container_use_devices=1` to allow containers to use devices.
在某些 Linux 发行版中，SELinux 可以防止容器访问 AMD GPU 设备。 在主机系统上，您可以运行 `sudo setsebool container_use_devices=1` 以允许容器使用设备。

### Metal (Apple GPUs) 

Ollama 通过 Metal API 在 Apple 设备上支持 GPU 加速。

## 单模型跨多卡（显存扩容）

只跑一个模型、想让多张卡一起承担时，**通常不需要任何特殊配置**。Ollama 官方 FAQ 对默认行为的描述是：

> When loading a new model, Ollama evaluates the required VRAM for the model against what is currently available. If the model will entirely fit on any single GPU, Ollama will load the model on that GPU. This typically provides the best performance as it reduces the amount of data transferring across the PCI bus during inference. If the model does not fit entirely on one GPU, then it will be spread across all the available GPUs.

即：**模型能完整装进某一张卡时就只装那张卡**（减少 PCI 总线传输，性能最好）；装不下时才自动摊到所有可见的 GPU 上。

因此"用上两块卡"有两个前提：

1. 让这一个 Ollama 实例同时看见两张卡（`CUDA_VISIBLE_DEVICES` 包含两张卡的编号或 UUID）；
2. 模型本身足够大，单卡装不下。

### 异构显存的实际能力

以 RTX 4090（24 GB）+ RTX 3060（12 GB）为例，合计约 36 GB 可用显存：

| 模型 | 显存需求（Q4） | 默认行为 |
| ---- | -------------- | -------- |
| 32B | 约 19–20 GB | 4090 单卡装得下，只用 4090，3060 闲置 |
| 32B Q5 / 长上下文 | 约 23–26 GB | 逼近 4090 上限，可考虑强制摊开 |
| 70B | 约 40 GB | 两卡合计不够，会溢出到内存，速度大幅下降 |

多卡在这里的价值是**显存扩容**——让原本装不下的模型能装下，而不是让单个请求更快。

### 显存并不会合并成一块

需要澄清一个常见误解：**多张卡的显存不会合并成一个统一的内存池**。

- **物理层面**：每张卡的显存有独立地址空间，程序不能像访问一块连续内存那样跨卡寻址。`nvidia-smi` 里看到的仍是两个独立设备，各自管理自己的分配表。
- **逻辑层面**：近似相加，但有折扣。Ollama 把模型按层切开、不同层放不同卡，于是"能装下的模型大小"约等于各卡容量之和减去开销——24 GB + 12 GB 实际可用约 30–33 GB，还要留出 KV cache 和系统保留空间。

这个"假合并"有三个硬限制：

1. **单层不可再拆**。切分粒度是"层"，某一层的所有权重必须整体装进一张卡。所以单层的显存占用不能超过最大的那张卡，再加卡也突破不了这个上限。
2. **短板效应**。小卡装满后，剩下的层只能堆到大卡或溢出到内存。24 GB + 12 GB 不等于两块 24 GB，异构组合的利用率天然低于同规格双卡。
3. **带宽税**。每生成一个 token，中间结果要在卡间经 PCIe 传一次。容量加上去了，但单请求延迟不会变好，甚至比单卡略慢。

**什么才是真合并？** 两种：一是 NVIDIA 的 NVLink + CUDA 统一内存（UVM），让多卡在硬件和驱动层共享地址空间——消费级 4090/3060 没有 NVLink，走不到这条路；二是 Apple Silicon 那种 SoC 统一内存，CPU/GPU 共享物理内存，架构上就不同。

**实际决策**：加卡等于买"能装下更大模型"的门票，不是买速度。想跑 70B Q4（约 40 GB），两块卡还不够；要跑得动且有点速度余量，得三张 24 GB 卡起步，或者直接上 48 GB 单卡——那才是"一层都不用拆"的干净方案。

### 配置

编辑 `/etc/systemd/system/ollama.service`：

```ini
[Service]
Environment="CUDA_VISIBLE_DEVICES=0,1"
Environment="OLLAMA_KEEP_ALIVE=-1"
```

```bash
sudo systemctl daemon-reload
sudo systemctl restart ollama
ollama run qwen2.5:32b
```

注意：如果此前按下一节配置过"一卡一模型"的多个实例，需要先停掉它们，否则端口和显卡绑定会冲突。

### 强制摊开

想让装得下单卡的模型也分摊到多卡时，可加：

```ini
Environment="OLLAMA_SCHED_SPREAD=1"
```

`OLLAMA_SCHED_SPREAD` 属于高级覆盖项，最新官方 FAQ 已不再列出，升级后建议实测确认是否仍生效。

**不要使用 `OLLAMA_NUM_GPU`**——它不是有效的环境变量。控制 GPU 层数要通过 Modelfile 的 `PARAMETER num_gpu <层数>` 或 API 请求体中的 `options.num_gpu`，默认值为自动装下全部可容纳的层。

### 性能预期：流水线并行而非张量并行

Ollama 按**层**切分模型，一层只在一张卡上计算，每个 token 都要跨卡传递中间结果。因此：

- 单请求速度基本不会翻倍，主要收益是"能装下"；PCIe 带宽是瓶颈
- 异构卡（24 GB + 12 GB）可以工作，Ollama 按各卡可用显存决定分配多少层，但小显存卡是短板
- 追求互不干扰与可预测延迟时，应采用下一节的"一卡一模型"多实例方案

### 验证

```bash
ollama ps                                    # PROCESSOR 列查看是否跨卡
nvidia-smi --query-gpu=index,memory.used --format=csv
journalctl -u ollama | grep -i gpu           # 日志含每层分配到哪张卡
watch nvidia-smi
```

![](../../Image/v/v2-6af2e1394b6921ffec872a1ba9c88b71_1440w.jpg)

## 不同模型固定到不同显卡（一卡一模型，多实例方案）

上一节解决的是**把一个大模型摊到多张卡**上，属于显存扩容。如果需求是**同时运行两个不同的模型，各自独占一张卡、互不抢占显存**（例如 4090 跑 32B 对话模型、3060 跑 7B 小模型），则不能用这个办法。

需要明确一个前提：**Ollama 没有"按模型名指定显卡"的开关**。模型放到哪张卡由调度器决定，`CUDA_VISIBLE_DEVICES` 只能限制**整个进程**能看见哪些卡。因此唯一可靠的做法是：**启动多个 `ollama serve` 实例，每个实例只绑定一张卡、监听不同端口，再按模型选择端口调用。**

### 1. 查看显卡 UUID

```bash
nvidia-smi -L
# GPU 0: UUID: GPU-xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx (NVIDIA GeForce RTX 4090)
# GPU 1: UUID: GPU-yyyyyyyy-yyyy-yyyy-yyyy-yyyyyyyyyyyy (NVIDIA GeForce RTX 3060)
```

数字编号可能因驱动重载而变化，长期使用建议用 UUID。

### 2. 显存分配参考

| 显卡 | 典型显存 | 建议模型 | 实例端口 |
| ---- | -------- | -------- | -------- |
| RTX 4090 | 24 GB（48 GB 魔改版更佳） | 32B Q4 / 14B Q8 / 70B Q4（部分层 offload） | 11434 |
| RTX 3060 | 12 GB（8 GB 版需降一档） | 7B Q4 / 14B Q4（12 GB 勉强）/ 1.5B | 11435 |

显存占用约等于"模型权重 + KV cache × 并发数 × 上下文长度"。显存较小的卡建议把 `num_ctx` 设为 4096、`num_parallel` 设为 1，避免 OOM。

### 3. Linux 双实例（systemd）

先停掉默认实例，否则 11434 端口被占用：

```bash
sudo systemctl stop ollama
```

新建两个单元文件，例如 `/etc/systemd/system/ollama-4090.service`：

```ini
[Unit]
Description=Ollama on RTX 4090
After=network-online.target

[Service]
Type=simple
User=ollama
Group=ollama
Environment="CUDA_VISIBLE_DEVICES=GPU-xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
Environment="OLLAMA_HOST=127.0.0.1:11434"
Environment="OLLAMA_KEEP_ALIVE=-1"
Environment="OLLAMA_MAX_LOADED_MODELS=1"
ExecStart=/usr/local/bin/ollama serve
Restart=always

[Install]
WantedBy=multi-user.target
```

再新建 `/etc/systemd/system/ollama-3060.service`，把 `CUDA_VISIBLE_DEVICES` 换成 3060 的 UUID、`OLLAMA_HOST` 换成 `127.0.0.1:11435`。

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now ollama-4090 ollama-3060
```

两个实例默认共用 `~/.ollama/models`，模型只需 `pull` 一次；若要彻底隔离可给每个实例设置不同的 `OLLAMA_MODELS` 目录。

临时调试时也可不开 systemd，直接在前台各开一个终端：

```bash
CUDA_VISIBLE_DEVICES=GPU-4090-UUID OLLAMA_HOST=127.0.0.1:11434 \
  OLLAMA_KEEP_ALIVE=-1 OLLAMA_MAX_LOADED_MODELS=1 ollama serve

CUDA_VISIBLE_DEVICES=GPU-3060-UUID OLLAMA_HOST=127.0.0.1:11435 \
  OLLAMA_KEEP_ALIVE=-1 OLLAMA_MAX_LOADED_MODELS=1 ollama serve
```

### 4. Windows 双实例

先退出托盘中默认运行的 Ollama，再开两个 PowerShell 窗口：

```powershell
$env:CUDA_VISIBLE_DEVICES="GPU-4090-UUID"
$env:OLLAMA_HOST="127.0.0.1:11434"
$env:OLLAMA_KEEP_ALIVE="-1"
$env:OLLAMA_MAX_LOADED_MODELS="1"
ollama serve
```

```powershell
$env:CUDA_VISIBLE_DEVICES="GPU-3060-UUID"
$env:OLLAMA_HOST="127.0.0.1:11435"
$env:OLLAMA_KEEP_ALIVE="-1"
$env:OLLAMA_MAX_LOADED_MODELS="1"
ollama serve
```

环境变量必须在 `ollama serve` **启动之前**设置，进程起来后再改无效。需要长期运行可用 NSSM 或任务计划程序注册为多个服务。

### 5. 调用与验证

```bash
# 模型目录共享，任意实例 pull 一次即可
ollama pull qwen2.5:32b
ollama pull qwen2.5:7b

# 按端口决定模型落在哪张卡
OLLAMA_HOST=http://127.0.0.1:11434 ollama run qwen2.5:32b
OLLAMA_HOST=http://127.0.0.1:11435 ollama run qwen2.5:7b

# API 调用同理
curl http://127.0.0.1:11435/api/chat -d '{"model":"qwen2.5:7b","messages":[...]}'
```

```bash
ollama ps        # 查看每个实例加载了哪个模型
nvidia-smi -l 2  # 逐卡观察显存与利用率，应各跑各的
```

如果上层应用只有一个入口地址，可在前面加一层 nginx 或自建反向代理，解析请求体中的 `model` 字段转发到对应端口——这是唯一能实现"按模型名自动分卡"的地方。

### 6. 常见误区

- **不要开 `OLLAMA_SCHED_SPREAD=1`**：它把一个模型摊到多卡，与"一卡一模型"的目标相反。
- **Modelfile 的 `PARAMETER main_gpu`** 只影响单实例内 llama.cpp 的调度起点，作用有限，不要指望靠它分配模型。
- **AMD 显卡**用 `ROCR_VISIBLE_DEVICES`；**Intel 或混合显卡走 Vulkan** 时用 `GGML_VK_VISIBLE_DEVICES=1` 指定独显索引，必要时用 `OLLAMA_VULKAN=0` 关闭 Vulkan 后端。
- **模型大于单卡显存**时，只能让该实例看见多张卡并开启 spread，此时它便不参与"一卡一模型"的隔离。