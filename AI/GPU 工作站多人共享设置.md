# GPU 工作站多人共享设置

**更新时间**：2026-12-29

**适用场景**：写项目手册 + 偶尔看图 + 常驻 GPU 程序（如大语言推理）

**服务器地址**：内网 `192.168.3.193` / 公网 `60.213.106.6`
- GPUStack UI：`http://192.168.3.193:8080`（内网）或 `http://60.213.106.6:8080`（公网）
- API Base URL：`http://192.168.3.193:80/v1`（内网，服务器本机或同内网调用）或 `http://60.213.106.6:80/v1`（公网，2026-12-29 实测 502 不可用，优先走内网）

**目录**：
- [第 1 节：多模态模型选择推荐](#第-1-节多模态模型选择推荐)
- [第 2 节：Conda 多用户环境配置](#第-2-节Conda-多用户环境配置)
- [第 3 节：GPUStack 基础知识](#第-3-节GPUStack-基础知识)
- [第 4 节：GPUStack 部署步骤](#第-4-节GPUStack-部署步骤)
- [第 5 节：API 连接与认证配置](#第-5-节API-连接与认证配置)
- [第 6 节：WorkBuddy 模型配置](#第-6-节WorkBuddy-模型配置)
- [第 7 节：上下文长度超限处理](#第-7-节上下文长度超限处理)
- [第 8 节：后端参数调优](#第-8-节后端参数调优)
- [第 9 节：回复内容重复输出排查与修复](#第-9-节回复内容重复输出排查与修复)
- [A 附录：实用命令仓库](#A-附录实用命令仓库)
- [B 参考资料](#B-参考资料)
- [C 后记：故障排查经验总结](#C-后记故障排查经验总结)

---

## 第 1 节：多模态模型选择推荐
### 1.1 推荐方案：Qwen3.5-9B

**需求场景**：写项目手册 + 偶尔看图，同时需要为常驻 GPU 程序预留足够显存空间

| 特性 | 数值 | 说明 |
|------|------|------|
| **规格** | Qwen3.5-9B | FP16 |
| **显存占用** | 约 18.00 GiB（BF16 权重，见 1.5 节） | 48 GB 卡上按 util 0.65 运行，留约 15+ GiB 给其他程序 |
| **上下文** | 262K tokens | 原生超长上下文 |
| **综合表现** | VS Qwen3-VL-8B | 对等，文本能力更强 |
| **多模态能力** | ✓ | 原生统一视觉语言模型 |

**适用**：写项目手册项目文档为主，偶尔看图，多模态能力对等但文本写作能力更强，显存占用最少，最容易为常驻程序留显存空间。

### 1.2 推荐方案：Qwen3-VL-8B-Instruct-FP8

| 特性 | 数值 | 说明 |
|------|------|------|
| **规格** | Qwen3-VL-8B-Instruct-FP8 | FP8 量化 |
| **显存占用** | ≈7 GB | 量化版本较省显存 |
| **OCR 能力** | OCRBench 89.6 / DocVQA 96.1 | OCR 表现更强 |
| **文本写作** | ✗ | 弱于 Qwen3.5-9B |

**适用**：看图需求多、文字处理要求不高的场景。

### 1.3 备选：Qwen3-32B-AWQ（纯文本写作专用）

| 特性 | 数值 | 说明 |
|------|------|------|
| **规格** | Qwen3-32B-AWQ | AWQ 量化 |
| **显存占用** | ≈18-20 GB | 需是纯文本场景 |
| **文本质量** | ▶▶ 写作质量最高 | 但无常驻程序空间 |

**适用**：纯文本写作场景，无多模态需求，没有常驻 GPU 程序的特殊场景。

### 1.4 本方案选择

**默认推荐**：**Qwen3.5-9B**
- 满足项目手册写作需求
- 多模态能力对等
- 显存占用最少
- 给常驻程序留约 15+ GB 空闲

### 1.5 关于「千问 14B」：能跑但不推荐换（2026-12-29 核对）

Qwen3.5 全系**没有 14B**（尺寸为 0.8B/2B/4B/9B/27B/35B-A3B/122B-A10B/397B-A17B，全部原生多模态）；14B 只有上一代 **`Qwen/Qwen3-14B-AWQ`**（纯文本，无视觉）。

| 维度 | Qwen3.5-9B（现用） | Qwen3-14B-AWQ |
|------|-------------------|---------------|
| 权重显存 | 18.00 GiB（BF16） | **9.31 GiB**（ModelScope 9.99 GB，AWQ 4bit） |
| 推荐 util | 0.65 | 0.50～0.55 |
| 留给常驻程序 | ≈15.7 GiB | **≈20～22.5 GiB**（更省） |
| 看图 | ✅ 原生统一视觉语言 | ❌ 纯文本 |
| 原生上下文 | 262,144 | 32,768（YaRN 可到 131K） |
| 代际 | Qwen3.5 新代 | Qwen3 上代，4bit 有精度损失 |

**反直觉点**：14B-AWQ 比 9B-BF16 省一半显存（4bit 量化 vs 未量化 BF16）。

**不推荐原因**：丢失看图能力（补一个 VL 模型反而更占显存）；Qwen3.5-9B 视觉理解全面超越 Qwen3-VL、文本写作与 agent 强于上代 Qwen3-14B；上下文从 262K 缩到 32K。

**仅在「彻底不需要看图、只要纯文本、想多留 5～7 GiB」时考虑**，后端参数：

```text
--gpu-memory-utilization=0.50
--max-model-len=32768
--max-num-seqs=4
--enable-auto-tool-choice
--tool-call-parser=hermes        # Qwen3 系列用 hermes，不是 qwen3_coder
--reasoning-parser=qwen3
```

改完需删除并重建实例生效。若想升级一档，Qwen3.5 下一档直接是 27B（FP8 28.77 GB，util 0.85 仅留 6.7～8 GiB），故 9B 仍是 48GB 单卡兼顾看图、写作与留显存的最佳点。

> 以上结论针对「多人共享、需给常驻 GPU 程序留显存」的场景。若整张 48 GB 卡独占跑单个大模型，选型见《AI/大模型.tex》「48\,GB 单卡模型选型」一节：首选 Qwen4-35B-A3B（4-bit）或 Qwen3.5-27B（Q8\_0）。

---
## 第 2 节：Conda 多用户环境配置

### 2.1 问题场景

在 Linux 服务器上为**新用户（如 `liubin`）**创建新环境后，发现该用户无法使用 `conda` 命令。

### 2.2 错误排除

**错误示例**：
```bash
conda init <错误参数> bash
# 返回：
conda init: error: argument SHELLS: invalid choice: '<用户名>' (choose from 'bash', 'fish', 'tcsh', 'xonsh', 'zsh', 'powershell')
```

**原因分析**：
- `conda init` 的后缀参数是 shell 类型（如 `bash`、`zsh`），而非用户名
- 新用户登录后，其配置的 shell 环境变量可能未包含 conda 的 PATH

### 2.3 配置步骤

#### 2.3.1 初始化 shell 环境

```bash
# 切换到新用户（如 liubin）
su - liubin

# 执行 conda shell 初始化（选择正确的 shell 类型）
conda init bash
```

**预期输出**：
系统会将以下配置自动写入 `~/.bashrc` 或 `~/.bash_profile`：
```bash
export PATH="$CONDA/bin:$PATH"
```

#### 2.3.2 使配置立即生效

```bash
source ~/.bashrc
# 或
source ~/.bash_profile
```

#### 2.3.3 验证 conda 命令

```bash
# 检查 conda 版本
conda --version

# 查看环境列表
conda env list
```

#### 2.3.4 创建与使用环境

```bash
# 创建新用户环境
conda create -n myenv python=3.11 -y

# 进入环境
conda activate myenv

# 安装依赖
pip install pillow

# 退出环境
conda deactivate
```

### 2.4 常见问题

#### 问题 1：用户 shell 非 bash

**检查当前 shell**：
```bash
echo $SHELL
```

**根据输出使用对应初始化命令**：
- bash → `conda init bash`
- zsh → `conda init zsh`
- fish → `conda init fish`
- tcsh → `conda init tcsh`

#### 问题 2：MINICONDA 废弃问题

**路径验证**：
```bash
echo $CONDA_ROOT
# 或
which conda
```

**修复方法**：
```bash
# 手动重新设置路径
export PATH="/path/to/your/miniconda3/bin:$PATH"
hash -r
conda init bash
source ~/.bashrc
```

### 2.5 完整示例流程

```bash
# === 切换到新用户 ===
su - liubin

# === 执行初始化 ===
conda init bash
source ~/.bashrc

# === 验证 ===
conda --version
conda env list

# === 创建环境并安装依赖 ===
conda create -n myenv python=3.11 -y
conda activate myenv
pip install pillow

# === 使用环境 ===
python 脚本.py

# === 退出环境 ===
conda deactivate
```

---
## 第 3 节：GPUStack 基础知识

### 3.1 GPUStack 简介

GPUStack 是一个多实例推理平台，支持在同一台 GPU 服务器上部署多个模型实例，适合共享 GPU 资源的场景。

**核心特性**：
- 支持多个模型实例同时运行
- 每个实例独立分配 GPU 显存
- 支持 vLLM 后端
- 内置 Prometheus 和 Grafana 监控
- OpenAI API 兼容端点

### 3.2 架构

```
┌─────────────────────────────────────┐
│             GPUStack Server          │
│  ┌─────────────────────────────────┐│
│  │    Model Instance: Instance 1    ││
│  │  - Model: Qwen3.5-9B            ││
│  │  - GPU Memory: 6 GB             ││
│  │  - API: http://IP:80/v1/models/01a2c... │
│  └─────────────────────────────────┘│
│  ┌─────────────────────────────────┐│
│  │    Model Instance: Instance 2    ││
│  │  - Model: Other Model           ││
│  │  - GPU Memory: 4 GB             ││
│  └─────────────────────────────────┘│
│  - Prometheus（监控）                │
│  - Grafana（可视化）                 │
└──────────────┬──────────────────────┘
               │
          OpenAI API 兼容
               │
        ┌──────┴──────┐
        ▼             ▼
   WorkBuddy      Open WebUI
  前端客户端      前端客户端
```

### 3.3 版本兼容性

**推荐版本**：v2.3.2 及之前版本
- v2.4+ 存在已知的 `max-model-len` 配置失效问题
- v2.3.2 国内可用：`swr.cn-south-1.myhuaweicloud.com/gpustack/gpustack:v2.3.2`

---
## 第 4 节：GPUStack 部署步骤

### 4.1 国内镜像源部署（推荐）

```bash
# 1. 使用华为云镜像源（国内可访问）
docker pull swr.cn-south-1.myhuaweicloud.com/gpustack/gpustack:v2.3.2

# 2. 在 GPU 服务器上启动
docker run -d \
  --name gpustack \
  --gpus all \
  -p 80:80 \
  -p 8080:8080 \
  -p 8081:8081 \
  swr.cn-south-1.myhuaweicloud.com/gpustack/gpustack:v2.3.2
```

### 4.2 访问 GPUStack UI

**UI 地址**：`http://<服务器 IP>:8080`

**界面入口**：
- **启动停止容器**：启动 GPUStack 服务
- **实例管理**：添加/管理模型实例
- **API Keys**：生成 API 访问密钥
- **日志/配置**：查看服务日志和配置

### 4.3 确认服务状态

```bash
# 查看容器 Bolck 状态
docker ps | grep gpustack

# 查看端口映射
docker ps --format '{{.Names}}\t{{.Ports}}\t{{.Status}}'
```

**预期输出示例**：
```
gpustack
80:80/tcp 8080:8080/tcp 8081:8081/tcp → 0.0.0.0:80→80
Up 2 hours (healthy)
```

---
## 第 5 节：API 连接与认证配置

### 5.1 API Key 生成

**步骤**：

1. 访问 `http://<服务器 IP>:8080`
2. 点击左侧 **「API Keys」** 菜单
3. 点击 **「创建 API Key」**
4. 命名（如 `workbuddy`）
5. 点击 **「创建」**
6. **复制 Key**（仅显示一次，后续无法查看）

**Key 格式**：`sk-xxxxxxxxxxxxxxxxxxxxxxxx`

**注意**：
- ❌ 不是 admin 登录密码
- ✅ 必须在 UI 左侧「API Keys」中生成
- ✅ `sk-` 前缀是 UI 生成的标准 Key 格式

### 5.2 Base URL 配置

**规则**：端口 `-p 80:80` 时，Base URL 为 `http://<IP>:80/v1`（不含 `/chat/completions`）

**本服务器实际地址**：
```
内网：http://192.168.3.193:80/v1    # 服务器本机或同内网调用
公网：http://60.213.106.6:80/v1     # 2026-12-29 实测 502，暂不可用
```

> ⚠️ 验证 API 是否可访问的命令：
```bash
curl -s -i http://192.168.3.193:80/v1/models -H "Authorization: Bearer <你的 API Key>"
```

**预期输出**：
```
HTTP/1.1 200 OK
...
{"data": [{"id": "xxxxxxxxx", "object": "model", ...}]}
```

### 5.3 模型实例创建

**步骤**：

1. UI 点击左侧 **「实例管理」** → **「添加实例」**
2. 填写基本信息：
   - **名称**：`qwen3.5-9b`
   - **模型参数**：`Qwen/Qwen3.5-9B`
3. **高级 → 后端参数**（关键！）：
   ```
   --gpu-memory-utilization=0.65
   --max-model-len=32768
   ```
4. 点击 **「提交」**
5. 等待实例启动：
   - UI 刷新至 **Running** 状态
   - 时长不少于 1 分钟

### 5.4 连接失败四段排查

**问题**：`Failed to connect endpoint http://...`

**排查流程**：

#### 第一段：查看容器状态

```bash
docker ps --format '{{.Names}}\t{{.Ports}}\t{{.Status}}'
```

**不合格状态**：
- `Exited (137)` - 内存溢出或异常退出
- `(unhealthy)` - 健康检查未通过
- `( restarting (1/5))` - 重启循环

**容器活着是前提条件**，不活着先排除容器异常。

#### 第二段：查看实例运行状态

**GPUStack UI** 刷新：
- ✅ 实例状态：`Running` / `Healthy`
- ✅ 时长 ≥1 分钟

#### 第三段：检查鉴权配置

**API Key 验证**：
```bash
curl -s http://<IP>:80/v1/models \
  -H "Authorization: Bearer <你的 API Key>" \
  -H "Content-Type: application/json"
```

**预期**：
- ✅ `HTTP 200`：返回模型列表
- ❌ `HTTP 401`：鉴权失败，检查 API Key 是否正确

#### 第四段：检查端口映射

```bash
docker ps | grep gpustack
```

**端口规则**：
- `-p 80:80` → Base URL 为 `http://<IP>:80/v1`
- `-p 8080:80` → Base URL 为 `http://<IP>:8080/v1`

**常见错误**：
- `PORT 80 被占用` → 修改端口
- 本地 `send inmediatelly returns 106` → 远程服务无法访问

**完整正确示例**：
```bash
PORT映射 --> PORT 确认 鉴权异常 --> API 鉴权键验证
┌─────────────────────┐    ┌─────────────┐    ┌─────────┐
│ GPUStack 首次使用    │    │ 连接失败     │    │  错误 401  │
│ 端口配置            │    │ 端口错了     │    │ 立即重试 │
│ Localhost 90x0 拒绝  │    │ 本地有程序占用│    │         │
│ → dev 有          │   │ → 远程就巨连接失败│    │         │
└─────────┬──────────┘    └─────────────┘    └─────────┘
          │
    HTTP 200 Model 列表
          │
 ┌────────┼────────┐
 │        ▼        │
 │ 远程就     │  本地就  拒绝    │
 │ 连接        │       了        │
 │ 失败了      │       请求     │
 └──────┬─────┘    └──────────┘
        │
   Base URL 写错
    (少了/v1)
```

---
## 第 6 节：WorkBuddy 模型配置

### 6.1 新建自定义模型

**步骤**：

1. WorkBuddy **模型管理** → **新建**
2. 填写基本参数：
   - **模型名称**：`qwen3.5-9b`
   - **Base URL**：`http://60.213.106.6:80/v1`
   - **API Key**：`sk-...`（UI 生成的 Key）
3. **高级参数**：
   ```yaml
   context_length: 32769   # 或实际配置的值
   temperature: 0.7        # 写手册场景
   top_p: 0.9              # 写手册场景
   ```

### 6.2 错误处理

#### 错误 1：`auto tool choice requires`

```
400 auto tool choice requires --enable-auto-tool-choice and
     --tool-call-parser to be set correctly or tool_choice set to null
```

**原因**：User Message 中包含 `<tool_code>` 标记，vLLM 后端未配置工具调用解析器

**修复方法**（已在第 8 节详述）：
- UI 编辑模型 → **高级 → 后端参数**
- 添加配置，然后**删除并重建实例**

#### 错误 2：400 上下文长度超限

```
maximum context length is 32768 tokens.
However, your prompt contains at least 32769 input tokens...
```

**原因**：系统提示词 + 工具定义 + 历史对话 + 附件 = 32769 token，超过实例配置的 `max-model-len`

**解决方案**：
- **方案 A**：精简输入，重建会话，不携带长历史
- **方案 B**：调整实例 `--max-model-len` 至 40960 或 65536（需重建实例）
- **方案 C**：WorkBuddy 侧调整模型配置

### 6.3 模型测试

**测试命令**：
```yaml
/popup/tool_code:
  name:
    - 图片内容提取与图表处理
  description:
    - 提取图片内容并处理，生成结构化文本
  parameters:
    image:
      type: string
      required: true
  name: image_tool
```

**测试方法**：
1. WorkBuddy **测试**按钮
2. System Message 填写测试提示词
3. User Message 填写测试内容
4. 发送测试 → 期待返回 `{"output": "xxx"}`

---
## 第 7 节：上下文长度超限处理

### 7.1 错误识别

```
400 This model's maximum context length is 32768 tokens.
However, your prompt contains at least 32769 input tokens,
which exceeds this limit even without any output tokens.
```

### 7.2 常见场景

| 场景 | 配置 | 实际 token | 超限情况 |
|------|------|-----------|----------|
| 新会话测试 | `--max-model-len=32768` | 32769 | 超限 1 token |
| 长历史对话 | `--max-model-len=65535` | 65536 | 超限 1 token |
| 图片 + 文本混合 | `--max-model-len=32768` | 40960 | 超限显著 |

### 7.3 排查步骤

1. **检查实例配置**：确认实例 `max-model-len` 是否已配置
2. **计算 token 数**：系统提示词 + 工具定义 + 历史对话 + 附件
3. **判断超限原因**：
   - 是否超过模型原生 context_length（如 32768）
   - 是否历史对话过长未及时清理

### 7.4 解决方案

#### 方案 A：精简输入（推荐）

**操作**：
1. WorkBuddy 新建会话
2. 仅保留系统提示词和当前任务
3. 不携带过大历史对话
4. 提交测试

#### 方案 B：调整实例参数

**前提**：确保模型原生支持更长 context（如 32768+）

**操作**：
1. GPUStack UI → **编辑实例** → **删除**
2. 重新创建实例，参数修改为：
   ```yaml
   --max-model-len=40960  # 或 65536
   ```
3. 等待实例运行至 Ready 状态

**门槛成本**：
- 实例 `max-model-len` 已设置 → **0 成本**，仅调整输入
- 实例 `max-model-len` 未设置 → 需删除重建实例

---
## 第 8 节：后端参数调优

### 8.1 常用参数清单

#### 显存管理

```yaml
--gpu-memory-utilization=0.65  # 当前设置
--gpu-memory-utilization=0.62  # 建议值（给常驻程序留更多余量）
```

**计算**（本机为 48 GB RTX 4090D 改装卡，驱动可见约 49140 MiB、可用约 46068 MiB ≈ 45.0 GiB）：
- 利用率：65% → vLLM 圈占约 29.25 GiB，预留约 15.75 GiB 给常驻程序（与 1.5 节一致）
- 利用率：62% → vLLM 圈占约 27.90 GiB，预留约 17.10 GiB 给常驻程序

#### 上下文长度

```yaml
--max-model-len=32768  # 默认值，节省 KV cache 显存
--max-model-len=40960  # 若需支持 40960 token，需重建实例
--max-model-len=65536  # 需模型原生支持
```

### 8.2 工具调用配置

**关键参数**：

```yaml
--enable-auto-tool-choice           # 启用自动工具调用
--tool-call-parser=qwen3_coder      # 指定工具调用解析器
--reasoning-parser=qwen3            # 思考内容解析器
```

**场景**：User Message 中包含 `<tool_code>` 标记

**完整示例**：

```yaml
模型设置：
  名称: qwen3.5-9b
  模型: Qwen/Qwen3.5-9B
  基础 URL: http://60.213.106.6:80/v1
  高级参数：
    --gpu-memory-utilization=0.65
    --max-model-len=32768
    --feature=tool_choice
    --enable-auto-tool-choice
    --tool-call-parser=qwen3_coder
    --reasoning-parser=qwen3
```

### 8.3 参数配置注意事项

1. **修改后端参数必须重建实例**：
   - UI 编辑 → 提交后仍需 **删除实例**
   - 再次 **添加** 生效
   - 仅提交不删除无法生效

2. **参数保存字段**：
   - `max-model-len`: `integer` 类型，如 `32768`
   - `gpu-memory-utilization`: `float` 类型，如 `0.65`

3. **实例运行状态**：
   - 后台运行时间不足 1 分钟的不合格
   - 需要达到 **Running** / **Healthy** 状态
   - 时长需不少于 1 分钟，否则认证超时

### 8.4 完整启动命令参考

```bash
docker run -d \
  --name vllm-instance \
  --gpus all \
  -p 80:80 \
  -v /data/models:/models \
  -v /data/logs:/logs \
  vllm/examples:vllm-0.xx \
  python -m vllm.entrypoints.openai.api_server \
  --model Qwen/Qwen3.5-9B \
  --host 0.0.0.0 \
  --port 80 \
  --gpu-memory-utilization 0.65 \
  --max-model-len 32768 \
  --enable-auto-tool-choice \
  --tool-call-parser qwen3_coder \
  --reasoning-parser qwen3 \
  --served-model-name qwen3.5-9b
```

---

## 第 9 节：回复内容重复输出排查与修复

**现象**：WorkBuddy 对话中同一段回复正文被逐字原样重复输出两遍（例如同一段说明连续出现两次）。注意与「文档目录编号重复」区分，二者不是同一问题。

### 9.1 先定位重复发生在哪一层

| 层级 | 可能原因 | 判定方式 |
|------|----------|----------|
| **后端层** | 模型 / vLLM 生成时复读（采样参数、思考循环、EOS 异常、推测解码退化） | 直接 curl GPUStack API，原始 `content` 也重复 |
| **前端层** | 流式分片被追加两次、前端重绘或重复请求 | curl 返回正常，只有 WorkBuddy 界面重复 |

**绕过 WorkBuddy 直测 API**（在服务器本机或同内网执行；外网客户端把 IP 换成公网 `60.213.106.6`）：

```bash
curl -s http://192.168.3.193:80/v1/chat/completions \
  -H "Authorization: Bearer sk-你的Key" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen3.5-9b",
    "stream": false,
    "messages": [{"role": "user", "content": "用一句话说明什么是 GPUStack"}]
  }'
```

查看 `choices[0].message.content`：也重复 → 按 9.2 处理；不重复 → 按 9.3 处理。

### 9.2 后端层修复

**方案 1：加重复惩罚（Qwen3.5 官方推荐，优先尝试）**

WorkBuddy **模型管理 → 编辑模型 → 高级参数**：

```yaml
temperature: 0.7
top_p: 0.8
presence_penalty: 1.5   # 官方推荐 0~2，压制复读
frequency_penalty: 0.2  # 可选，抑制高频重复
```

- Qwen3.5 官方四组采样参数中 `presence_penalty` 为 1.5～2.0，`repetition_penalty` 默认 1.0
- `repetition_penalty` 不建议一上来拉高（>1.2 容易损伤文字质量），先用 `presence_penalty=1.5`

**方案 2：关闭思考模式**

Qwen3.5 不支持 `/think`、`/nothink` 软切换，只能通过参数控制：

- 请求体传 `chat_template_kwargs: {"enable_thinking": false}`，或
- vLLM 后端参数加 `--default-chat-template-kwargs '{"enable_thinking": false}'`

保留 `--reasoning-parser qwen3`。思考循环（thinking loop）是重复输出的常见来源，写项目手册场景无需思考过程。

**方案 3：新建会话，历史不带 `<think>` 片段**

多轮历史回传思考内容会显著提高复读概率，也与第 7 节 token 超限同源。

**方案 4：排查 MTP / 推测解码**

若实例配置了 `--speculative-config`，先去掉测一轮，排除推测解码退化导致的输出重复。

**注意**：修改后端参数后必须**删除并重建实例**才生效（见 C.2 第 2 条）。

### 9.3 前端层修复

1. 刷新页面 / 重发当前会话，先用短 prompt 测试是否所有回复都重复
2. 若只在带工具调用或长回复时重复，考虑流式分片拼接或前端重绘问题：尝试关闭流式输出、换浏览器或更新客户端
3. 换一个模型实例（如 Qwen3-VL-8B）交叉验证，区分是实例问题还是 WorkBuddy 侧问题

### 9.4 推荐处置顺序

```text
curl 直测 API
  ├─ 也重复 → 加 presence_penalty=1.5 + 关闭 enable_thinking + 新建会话
  └─ 不重复 → 首选关闭 enable_thinking 缩短流式；仍偶发则刷新重发 / 关闭流式
```

### 9.5 实测记录（2026-12-29，192.168.3.193）

**环境**：GPUStack + `qwen3.5-9b`，`/v1/models` 返回模型 ID 为 `qwen3.5-9b`；公网 `60.213.106.6:80` 当天实测 502（upstream connect failed），内网 `192.168.3.193:80` 正常。

| 测试项 | 结果 | 说明 |
|--------|------|------|
| 非流式对话 ×2 | 正文均正常，无重复；40s / 62s | `reasoning_tokens` 2021 / 3126，默认开启思考 |
| 流式对话 | 3604 个 chunk，正文 65 字正常，无重复；74s | 思考占 3500+ chunk，字段为 `delta.reasoning` |
| 关闭思考后 | 0.78s，34 tokens，`reasoning_tokens=0` | 正文干净，响应大幅提速 |

**结论**：重复输出发生在 WorkBuddy 客户端层（长流式过程的渲染/重发/拼接），GPUStack 后端原始返回未重复。

**推荐配置（WorkBuddy 模型高级参数）**：

```yaml
chat_template_kwargs: {"enable_thinking": false}
temperature: 0.7
top_p: 0.8
presence_penalty: 1.5
```

或从后端统一关闭：`--default-chat-template-kwargs '{"enable_thinking": false}'`，修改后删除重建实例。

**注意**：GPUStack 流式思考字段名为 `delta.reasoning`，并非 OpenAI 标准 `delta.reasoning_content`；客户端若按标准字段解析或把它与正文混拼，可能在长思考流中出现异常。

### 9.6 GPUStack 侧统一关闭思考模式（推荐）

在服务端关闭后，所有客户端（WorkBuddy、Open WebUI 等）都生效，无需逐个配置。

**操作步骤**：

1. 访问 `http://192.168.3.193:8080` → **模型服务 → 部署** → 找到 `qwen3.5-9b` → **编辑（Edit）**
2. 展开 **高级（Advanced）→ 后端参数（Backend Parameters）**，在原有参数后追加一行：

```text
--default-chat-template-kwargs '{"enable_thinking": false}'
```

保留原有参数，完整示例：

```text
--gpu-memory-utilization=0.65
--max-model-len=32768
--enable-auto-tool-choice
--tool-call-parser=qwen3_coder
--reasoning-parser=qwen3
--default-chat-template-kwargs '{"enable_thinking": false}'
```

3. **保存后必须删除实例重建**：官方说明编辑部署不会应用到已有实例，需到实例列表点 `>` → 实例省略号菜单 → **删除（Delete）**，GPUStack 按新配置自动重建，等待 `Ready / Running` 且运行满 1 分钟

**参数格式**：GPUStack 支持 `--key '{"a": b}'`（shell 风格空格拆分）与 `--key={"a": b}`（等号）两种形式；若后端 `Flag Format` 设为 Equal Sign，用等号形式。

**验证生效**：

```bash
curl -s http://192.168.3.193:80/v1/chat/completions \
  -H "Authorization: Bearer <你的 API Key>" \
  -H "Content-Type: application/json" \
  -d '{"model":"qwen3.5-9b","stream":false,"messages":[{"role":"user","content":"用一句话说明什么是 GPUStack"}]}'
```

`usage.completion_tokens_details.reasoning_tokens` 变为 **0**、响应降到 1 秒内即生效。

**备选入口**：**模型服务 → 推理后端 → vLLM → 编辑 → Default Backend Parameters** 加同一行，可对后续新部署预填（已存在实例仍需重建）。

**版本兼容**：若启动报 `unrecognized arguments: --default-chat-template-kwargs`，说明内置 vLLM 版本偏旧，需在「推理后端 → vLLM → 编辑 → 版本配置」添加较新的自定义版本（名称必须以 `-custom` 结尾），再重建实例。

---
## A 附录：实用命令仓库

### A.1 容器状态监控

```bash
# 查看所有容器状态和端口
docker ps --format '{{.Names}}\t{{.Ports}}\t{{.Status}}'

# 查看所有容器（包括已退出的）
docker ps -a

# 查看 GPU 使用情况
nvidia-smi
```

### A.2 日志查看

```bash
# GPUStack 主服务日志
docker logs -f gpustack | grep "INFO  Listening"

# 具体实例日志
docker logs <实例容器 ID> | grep "ERROR"
```

### A.3 文件备份

```bash
# 备份 GPUStack 数据
docker cp gpustack:/data <本地备份路径>

# 恢复数据
docker cp <本地备份路径> gpustack:/data
```

### A.4 示例代码

```yaml
/popup/tool_code:
  name:
    - 图片内容提取与图表处理
  description:
    - 提取图片内容并处理，生成结构化文本
  parameters:
    image:
      type: string
      required: true
      description: 要处理的图片路径或 URL
  name: extract_chart_images
```

---
## B 参考资料

### B.1 模型与文档资源

- Qwen3.5 官方文档：[Qwen3.5 Model Overview](https://www.modelscope.cn/page/Qwen3.5)
- GPUStack 官方文档：[GPUStack Documentation](https://docs.gpustack.io/)
- vLLM 官方文档：[vLLM Documentation](https://vllm.readthedocs.io/)
- ModelScope 权重下载地址：[ModelScope Model Zoo](https://modelscope.cn/models)

### B.2 Xinference 卸载与模型管理

- **卸载 Xinference**：使用 `pip uninstall xinference`（xinference 以 pip 包形式安装，非 conda）
- **模型下载路径查询**：
  ```bash
  find /root/.xinference -name "*.safetensors"
  find ~/.cache/huggingface -name "*.safetensors"
  ```
- **模型位置**：默认存储于 `~/.xinference` 或 `~/.cache/huggingface`

---
## C 后记：故障排查经验总结

### C.1 故障历史时间线

| 日期 | 故障现象 | 根本原因 | 解决方案 |
|------|----------|----------|----------|
| 2026-12-28 | 连接失败 | Base URL 缺少 `/v1`、API Key 格式错误 | UI 生成正确 API Key（`sk-` 前缀），Base URL 配置为 `http://<IP>:80/v1` |
| 2026-12-28 | `auto tool choice requires` 400 错误 | vLLM 未配置工具调用参数 | 添加 `--enable-auto-tool-choice`、`--tool-call-parser=qwen3_coder`，删除重建实例 |
| 2026-12-28 | 超限 32769>>>32768 | 系统提示词 + 工具 + 历史 > 实例 `max-model-len` | 精简输入或使用 `--max-model-len=40960/65536`，需重建实例 |
| 2026-12-28 | 超限 65536>>>65535 | 同样超限场景，但实例配置为 65535 | 同上文，可调整为 65536 或精简输入 |
| 2026-12-28 | Conda 新用户无法使用 | `conda init <用户名>` 错误 | 使用 `conda init bash` 再 `source ~/.bashrc` |
| 2026-12-28 | Xinference 卸载失败 | 误用 `conda uninstall` | 改用 `pip uninstall xinference` |

### C.2 关键教训

1. **Base URL 必须带 `/v1`**：这是 GPUStack API 开放的根路径，Endpoints 通过 `/v1/models/{id}/instances/{instance_id}` 访问具体实例
2. **后端参数需重建实例**：UI 编辑提交后必须删除再添加，否则不生效
3. **实例需运行满 1 分钟**：状态为 `BackGround / Inited` 的不合格，需 `Ready / Running` 状态
4. **token 超限是积累量**：系统提示词 + 工具定义 + 历史对话 + 附件 = 总 token，不是单一因素
5. **Conda init 参数是 shell 类型**：不是用户名，而是 `bash`/`zsh`/`fish` 等
6. **Xinference 用 pip 安装**：卸载也必须用 `pip uninstall`

---

*文档版本：v1.0*  
*创建时间：2026-12-28*  
*最后更新：2026-12-29*
