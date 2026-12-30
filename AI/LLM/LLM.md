# LLM 

## 一、LLM 基本概念

### 1.1 什么是 LLM？

LLM（Large Language Model）即大语言模型，是一种基于深度学习的人工智能系统，能够理解和生成人类语言。

**核心特点：**
- **大规模参数**：通常具有数十亿甚至数万亿个参数
- **自监督学习**：从海量文本数据中自动学习语言规律
- **上下文理解**：能够理解长文本的上下文关系
- **多任务能力**：通过提示词（Prompt）完成各种语言任务

### 1.2 技术演进历程

| 阶段 | 代表模型 | 关键突破 |
|------|----------|----------|
| 早期 | ELMo (2018) | 预训练语言模型的开端 |
| 里程碑 | BERT (2018) | 双向Transformer架构 |
| 生成式 | GPT (2018) | 因果语言模型 |
| 大规模 | GPT-3 (2020) | 千亿参数，few-shot学习 |
| 对话时代 | ChatGPT (2022) | 强化学习人类反馈 |

## 二、核心原理：Transformer 架构

### 2.1 Transformer 简介

Transformer 是 LLM 的核心架构，由 Vaswani 等人在 2017 年提出。其核心创新是 **自注意力机制**（Self-Attention）。

### 2.2 自注意力机制原理

自注意力机制让模型能够在处理每个词时，关注输入序列中其他词的相关性。

**计算过程：**
```
对于每个位置 i：
1. 生成三个向量：Query (Q), Key (K), Value (V)
2. 计算注意力分数：score = Q × K^T / √d_k
3. 通过 Softmax 归一化得到权重
4. 加权求和：Output = Attention(score) × V
```

**多头注意力**：使用多个注意力头并行计算，捕捉不同类型的关系。

### 2.3 Transformer 架构图

```
输入 Embedding
    ↓
┌─────────────────────────────────────────┐
│         编码器 (Encoder)                │
│  ┌─────────────────────────────────┐   │
│  │ Multi-Head Attention           │   │
│  └─────────────────────────────────┘   │
│  ┌─────────────────────────────────┐   │
│  │ Feed Forward Network            │   │
│  └─────────────────────────────────┘   │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│         解码器 (Decoder)                │
│  ┌─────────────────────────────────┐   │
│  │ Masked Multi-Head Attention     │   │
│  └─────────────────────────────────┘   │
│  ┌─────────────────────────────────┐   │
│  │ Encoder-Decoder Attention       │   │
│  └─────────────────────────────────┘   │
│  ┌─────────────────────────────────┐   │
│  │ Feed Forward Network            │   │
│  └─────────────────────────────────┘   │
└─────────────────────────────────────────┘
    ↓
输出层 (Softmax)
```

---

## 三、LLM 训练流程

### 3.1 训练阶段概述

LLM 训练通常分为两个阶段：

**阶段一：预训练（Pre-training）**
- 目标：学习通用语言知识
- 数据：海量无标签文本（书籍、网页、文章等）
- 任务：预测下一个词（Causal Language Modeling）

**阶段二：微调（Fine-tuning）**
- 目标：适应特定任务
- 数据：有标签的任务数据
- 方法：在预训练模型基础上继续训练

### 3.2 训练数据准备

**数据要求：**
- **大规模**：通常需要数十亿到数万亿 tokens
- **高质量**：文本干净、多样化、无噪声
- **多样性**：覆盖多种领域和风格

**数据预处理步骤：**
1. **文本清洗**：去除噪声、特殊字符
2. **分词**：将文本切分为子词（Subword）
3. **编码**：转换为数字索引
4. **分块**：按固定长度截断或填充

### 3.3 损失函数

LLM 主要使用 **交叉熵损失**（Cross-Entropy Loss）：

```python
# 简化的损失计算
import torch.nn.functional as F

# logits: 模型输出的概率分布 (batch_size, seq_len, vocab_size)
# labels: 真实标签 (batch_size, seq_len)
loss = F.cross_entropy(logits.view(-1, vocab_size), labels.view(-1))
```

### 3.4 训练策略

**关键技术：**

| 技术 | 作用 |
|------|------|
| **梯度累积** | 模拟大批次训练，节省显存 |
| **混合精度训练** | 使用FP16/FP8加速训练 |
| **学习率调度** | 预热后衰减，稳定训练 |
| **权重衰减** | 正则化，防止过拟合 |
| **分布式训练** | 多GPU/多节点并行 |

---

## 四、关键参数详解

### 4.1 模型架构参数

#### embed_dim（嵌入维度）
- **含义**：每个词向量的维度大小
- **作用**：决定模型能捕捉到的语义信息丰富程度
- **常见值**：512（小模型）→ 768（BERT-base）→ 1024（大模型）
- **类比**：就像用多少个特征来描述一个词（比如"猫"可以用[可爱, 毛茸茸, 会叫, ...]来描述）

#### num_layers（层数）
- **含义**：Transformer 的堆叠层数
- **作用**：层数越多，模型能学习到越复杂的特征组合
- **常见值**：6（基础版）→ 12（BERT-base）→ 24（GPT-3）
- **类比**：多层过滤器，每一层提取不同层次的特征

#### num_heads（注意力头数）
- **含义**：多头注意力机制中的"头"数量
- **作用**：每个头学习不同类型的注意力关系（句法、语义、指代等）
- **常见值**：8 或 16
- **类比**：用多个"视角"同时观察文本

#### vocab_size（词汇表大小）
- **含义**：模型能识别的不同词/子词数量
- **作用**：决定模型的词汇覆盖范围
- **常见值**：30k ~ 50k（中文），50k ~ 100k（英文）

### 4.2 训练参数

#### batch_size（批次大小）
- **含义**：每次训练时同时处理的样本数量
- **作用**：影响训练速度和稳定性
- **常见值**：8 ~ 256（取决于显存大小）
- **权衡**：越大训练越快，但需要更多显存

#### learning_rate（学习率）
- **含义**：参数更新的步长
- **作用**：决定模型学习的快慢
- **常见值**：1e-4 ~ 3e-4
- **权衡**：太大可能不收敛，太小训练太慢

#### num_epochs（训练轮数）
- **含义**：训练数据被遍历的次数
- **作用**：控制训练时长
- **常见值**：3 ~ 10（预训练可能需要更多）

### 4.3 其他重要参数

#### max_length（最大序列长度）
- **含义**：模型能处理的最长文本长度
- **常见值**：512（BERT）→ 1024（GPT-2）→ 2048+（GPT-3）

#### hidden_dim（隐藏层维度）
- **含义**：Transformer 前馈网络的隐藏层大小
- **通常设置**：embed_dim × 4（比如 embed_dim=512，则 hidden_dim=2048）

#### dropout（丢弃率）
- **含义**：训练时随机丢弃神经元的比例
- **作用**：防止过拟合
- **常见值**：0.1 ~ 0.3

### 4.4 参数选择参考

| 参数 | 小模型 | 中等模型 | 大模型 |
|------|--------|----------|--------|
| embed_dim | 256-512 | 768-1024 | 1024-2048 |
| num_layers | 3-6 | 6-12 | 12-96 |
| num_heads | 4-8 | 8-16 | 16-64 |
| batch_size | 8-32 | 32-128 | 128-1024 |

### 4.5 数值精度详解

在深度学习中，**精度**指的是用来存储和计算数据的数值格式，主要影响显存占用、计算速度和模型精度。

#### 常见精度类型对比

| 精度类型 | 比特数 | 数值范围 | 显存占用 | 特点 |
|----------|--------|----------|----------|------|
| **FP32** | 32位 | ±3.4×10³⁸ | 最大 | 标准精度，精度最高 |
| **FP16** | 16位 | ±6.1×10⁴ | 1/2 | 半精度，显存减半，速度提升 |
| **BF16** | 16位 | ±3.4×10³⁸ | 1/2 | Brain浮点，动态范围大 |
| **FP8** | 8位 | 依实现而定 | 1/4 | 超低精度，极致压缩 |
| **INT8** | 8位 | -128 ~ 127 | 1/4 | 整数量化，推理常用 |

#### FP32（单精度浮点数）
- **含义**：32位浮点数，是传统深度学习训练的标准精度
- **优点**：精度最高，数值范围大
- **缺点**：显存占用大，计算速度较慢
- **用途**：需要高精度计算的场景，如模型初始化

#### FP16（半精度浮点数）
- **含义**：16位浮点数，是混合精度训练的核心
- **优点**：显存占用仅为FP32的一半，计算速度提升2-4倍（GPU原生支持）
- **缺点**：数值范围较小，可能出现溢出
- **用途**：主流混合精度训练

#### BF16（Brain浮点）
- **含义**：专为深度学习设计的16位格式
- **优点**：动态范围与FP32相同，不易溢出
- **缺点**：精度略低于FP16
- **用途**：训练稳定性要求高的场景

#### INT8（8位整数）
- **含义**：8位整数，主要用于模型推理
- **优点**：显存占用仅为FP32的1/4，推理速度大幅提升
- **缺点**：需要量化过程，可能损失精度
- **用途**：模型部署和推理

#### 混合精度训练原理

混合精度训练结合了FP32和FP16的优点：

```python
# PyTorch 混合精度训练示例
from torch.cuda.amp import GradScaler, autocast

scaler = GradScaler()

for batch in train_loader:
    optimizer.zero_grad()
    
    # 前向传播使用FP16
    with autocast():
        logits = model(inputs)
        loss = criterion(logits, labels)
    
    # 反向传播时放大梯度，避免下溢
    scaler.scale(loss).backward()
    
    # 更新参数（自动处理梯度缩放）
    scaler.step(optimizer)
    scaler.update()
```

**工作流程：**
1. **前向传播**：用FP16计算，节省显存和时间
2. **梯度计算**：用FP32存储梯度，保持精度
3. **参数更新**：用FP32更新，保证稳定性

#### 精度选择建议

| 场景 | 推荐精度 |
|------|----------|
| 模型训练 | FP16（混合精度） |
| 稳定训练 | BF16 |
| 模型推理 | INT8 |
| 高精度需求 | FP32 |

---

## 五、代码实战：从零训练一个小型 LLM

### 5.1 环境准备

```bash
# 安装依赖
pip install torch transformers datasets accelerate tokenizers
```

### 5.2 定义模型架构

```python
import torch
import torch.nn as nn
from torch.nn import functional as F

class MiniGPT(nn.Module):
    def __init__(self, vocab_size, embed_dim=512, num_layers=6, num_heads=8):
        super().__init__()
        
        # Embedding层
        self.token_embedding = nn.Embedding(vocab_size, embed_dim)
        self.positional_embedding = nn.Embedding(1024, embed_dim)
        
        # Transformer解码器层
        self.transformer = nn.TransformerDecoder(
            nn.TransformerDecoderLayer(
                d_model=embed_dim,
                nhead=num_heads,
                dim_feedforward=embed_dim * 4,
                batch_first=True
            ),
            num_layers=num_layers
        )
        
        # 输出层
        self.fc = nn.Linear(embed_dim, vocab_size)
        
    def forward(self, x):
        # x: (batch_size, seq_len)
        
        # 添加位置编码
        seq_len = x.size(1)
        positions = torch.arange(0, seq_len, device=x.device)
        pos_emb = self.positional_embedding(positions).unsqueeze(0)
        
        # 词嵌入 + 位置嵌入
        emb = self.token_embedding(x) + pos_emb
        
        # 生成因果掩码（防止看到未来的token）
        causal_mask = nn.Transformer.generate_square_subsequent_mask(seq_len).to(x.device)
        
        # Transformer解码
        output = self.transformer(emb, memory=emb, tgt_mask=causal_mask)
        
        # 预测下一个词
        logits = self.fc(output)
        
        return logits
```

### 5.3 数据加载与预处理

```python
from datasets import load_dataset
from tokenizers import Tokenizer
from tokenizers.models import BPE
from tokenizers.trainers import BpeTrainer
from tokenizers.pre_tokenizers import Whitespace

# 加载示例数据集（使用WikiText）
dataset = load_dataset("wikitext", "wikitext-103-v1", split="train")

# 训练BPE分词器
tokenizer = Tokenizer(BPE(unk_token="[UNK]"))
tokenizer.pre_tokenizer = Whitespace()
trainer = BpeTrainer(special_tokens=["[UNK]", "[PAD]", "[CLS]", "[SEP]"])

# 准备训练数据
def get_corpus():
    for example in dataset:
        yield example["text"]

tokenizer.train_from_iterator(get_corpus(), trainer=trainer)
tokenizer.save("tokenizer.json")

# 数据预处理函数
def preprocess_function(examples):
    return tokenizer(examples["text"], truncation=True, max_length=512, padding="max_length")

processed_dataset = dataset.map(preprocess_function, batched=True)
processed_dataset.set_format(type="torch", columns=["input_ids"])
```

### 5.4 训练循环

```python
import torch.optim as optim
from torch.utils.data import DataLoader, random_split

# 超参数设置
vocab_size = tokenizer.get_vocab_size()
batch_size = 8
lr = 3e-4
num_epochs = 10

# 创建模型
model = MiniGPT(vocab_size).cuda() if torch.cuda.is_available() else MiniGPT(vocab_size)

# 优化器和损失函数
optimizer = optim.AdamW(model.parameters(), lr=lr)
criterion = nn.CrossEntropyLoss()

# 数据加载器
train_loader = DataLoader(processed_dataset, batch_size=batch_size, shuffle=True)

# 训练循环
model.train()
for epoch in range(num_epochs):
    total_loss = 0
    for batch in train_loader:
        inputs = batch["input_ids"].to(model.device)
        
        # 输入是前n-1个token，标签是后n-1个token
        logits = model(inputs[:, :-1])
        labels = inputs[:, 1:]
        
        # 计算损失
        loss = criterion(logits.reshape(-1, vocab_size), labels.reshape(-1))
        
        # 反向传播
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
        
        total_loss += loss.item()
    
    avg_loss = total_loss / len(train_loader)
    print(f"Epoch {epoch+1}/{num_epochs}, Loss: {avg_loss:.4f}")

# 保存模型
torch.save(model.state_dict(), "minigpt.pth")
```

### 5.5 文本生成

```python
def generate_text(model, tokenizer, prompt, max_length=100):
    model.eval()
    device = next(model.parameters()).device
    
    # 编码输入
    input_ids = tokenizer.encode(prompt).ids
    input_ids = torch.tensor(input_ids, device=device).unsqueeze(0)
    
    with torch.no_grad():
        for _ in range(max_length):
            # 预测下一个token
            logits = model(input_ids)
            next_token = torch.argmax(logits[:, -1, :], dim=-1)
            
            # 添加到序列
            input_ids = torch.cat([input_ids, next_token.unsqueeze(0)], dim=1)
            
            # 终止条件
            if next_token.item() == tokenizer.token_to_id("[SEP]"):
                break
    
    # 解码输出
    output = tokenizer.decode(input_ids[0].tolist())
    return output

# 使用示例
prompt = "人工智能是"
generated = generate_text(model, tokenizer, prompt)
print(generated)
```

---

## 六、进阶训练技巧

### 6.1 LoRA 微调

LoRA（Low-Rank Adaptation）是一种高效的微调方法，只训练少量参数：

```python
from peft import get_peft_model, LoraConfig

# 配置LoRA
lora_config = LoraConfig(
    r=16,  # 秩
    lora_alpha=32,
    target_modules=["q_proj", "v_proj"],
    lora_dropout=0.05,
    bias="none",
    task_type="CAUSAL_LM"
)

# 应用LoRA
model = get_peft_model(model, lora_config)
model.print_trainable_parameters()
```

### 6.2 RLHF（人类反馈强化学习）

RLHF 是提升模型对话能力的关键技术：

1. **收集人类偏好数据**：让标注者对模型输出进行排序
2. **训练奖励模型**：预测人类偏好的分数
3. **强化学习微调**：使用PPO算法优化策略

```python
# 简化的PPO训练流程
from trl import PPOTrainer, PPOConfig

ppo_config = PPOConfig(
    batch_size=16,
    learning_rate=1e-5,
    gamma=0.99,
)

ppo_trainer = PPOTrainer(
    config=ppo_config,
    model=model,
    ref_model=model,
    tokenizer=tokenizer
)

# PPO训练循环
for batch in ppo_trainer.dataloader:
    query_tensors = batch["input_ids"]
    
    # 生成响应
    response_tensors = ppo_trainer.generate(
        query_tensors,
        max_new_tokens=50,
        do_sample=True
    )
    
    # 计算奖励
    rewards = calculate_rewards(query_tensors, response_tensors)
    
    # 更新模型
    stats = ppo_trainer.step(query_tensors, response_tensors, rewards)
```

---

## 七、训练资源与工具

### 7.1 常用框架

| 框架 | 特点 |
|------|------|
| **PyTorch** | 灵活，适合研究 |
| **TensorFlow** | 生产部署友好 |
| **JAX** | 自动微分，适合大规模计算 |

### 7.2 分布式训练工具

- **PyTorch Distributed**：原生分布式支持
- **DeepSpeed**：微软开源，优化显存使用
- **Megatron-LM**：NVIDIA大规模训练框架
- **FSDP**：PyTorch完全分片数据并行

### 7.3 数据集资源

| 数据集 | 规模 | 用途 |
|--------|------|------|
| **BookCorpus** | 1.1亿token | 预训练 |
| **Wikipedia** | 25亿token | 百科知识 |
| **Common Crawl** | 数万亿token | 大规模预训练 |
| **OpenWebText** | 80亿token | 高质量网页文本 |

---

## 八、常见问题

### 8.1 显存不足怎么办？

1. 使用 **梯度累积**
2. 启用 **混合精度训练**
3. 使用 **模型并行** 或 **数据并行**
4. 减小批次大小或模型规模

### 8.2 训练不收敛怎么办？

1. 检查学习率是否合适
2. 增加训练数据量
3. 检查数据预处理是否正确
4. 尝试不同的初始化方法

### 8.3 如何评估模型质量？

- **Perplexity**：语言模型的标准指标
- **BLEU/Rouge**：文本生成任务
- **人工评估**：对话质量评估

---

## 九、学习资源推荐

### 在线课程
- Stanford CS224N：深度学习与自然语言处理
- MIT 6.S191：深度学习入门

### 书籍
- 《深度学习》（Goodfellow）
- 《Attention Is All You Need》论文
- 《Hands-On Machine Learning with Scikit-Learn, Keras & TensorFlow》

### 开源项目
- Hugging Face Transformers
- OpenAI GPT系列
- Meta LLaMA
- Google PaLM

---

## 十、总结

LLM 的核心是 **Transformer 架构** 和 **自监督学习**。训练流程分为预训练和微调两个阶段。通过本教程，你可以：

1. 理解 LLM 的基本原理
2. 实现一个简单的 GPT 模型
3. 掌握基本的训练流程
4. 了解进阶的训练技巧

建议从小型模型开始实践，逐步深入到更大规模的训练！

---

**作者**：LLM入门教程  
**版本**：1.0  
**日期**：2026年4月
