# 为什么 llama.cpp 跑同一模型的显存占用比 vLLM 小

核心结论：**主要是"显存分配哲学"不同，其次是运行时开销和权重精度差异**。vLLM 不是"泄漏"或"低效"，它是主动把显存吃满换取高并发吞吐。

## 1. KV Cache：最大的一块差异（通常是主因）

| | vLLM | llama.cpp |
|---|---|---|
| 分配策略 | 启动时按 `--gpu-memory-utilization`（传统默认 0.92；新版 CUDA/ROCm 上 extensible KV cache 默认 1.0，按实测剩余显存）把**几乎全部剩余显存**做成 PagedAttention 的 KV block 池 | 只分配 `-c` 指定上下文的连续 KV cache + 一个 compute buffer，然后就停 |
| 无请求时 | `nvidia-smi` 显示显存几乎占满 | 只占 权重 + KV + buffer，剩余显存空着 |
| KV 精度 | 默认 BF16/FP16（2 字节/元素），可 `--kv-cache-dtype fp8` | 默认 F16，可用 `-ctk q8_0 -ctv q8_0` 甚至 q4_0 直接减半/再减半 |

举个量级例子：48GB 卡上跑 Qwen3-32B，`llama-server -ngl 99 -c 32768` 约 18.4 GiB 权重 + 8.0 GiB KV ≈ 26.4 GiB，还剩 18 GiB 给别人；vLLM 则会把 40+ GiB 全圈下来当 KV 池，可容纳约十几万 token 的并发请求。

> ⚠️ 一个常见误解：llama.cpp 的 KV **也不是按需增长的**，它在启动时就按 `-c` 预分配好了；只是上限由你显式指定，而 `llama-server` 默认 4 个槽共享同一个 `-c` 总量（`-np` 调大不会额外复制 KV，但上下文要相应加大）。

## 2. 框架与运行时固定开销

- **vLLM**：PyTorch + CUDA/cuBLAS + `torch.compile` 编译产物 + **CUDA Graph 捕获**（V1 默认 `-O2` 全图捕获，要为多个 batch size 预留内存，比 V0 更吃显存）+ 启动 profiling/warmup 的 activation 峰值 + EngineCore 多进程/NCCL 等，基线开销约 1~3 GB。
- **llama.cpp**：C/C++ + ggml，无 Python/PyTorch 运行时，依赖极少，基线约数百 MB。
- 补充：GGUF 的 mmap 加载主要省的是**系统内存和加载时间**，不是显存；全量 offload 时权重还是要完整拷进 VRAM。

## 3. "同样的模型"往往权重精度并不一样

vLLM 读 HF safetensors（BF16 / FP8 / AWQ / GPTQ / NVFP4），llama.cpp 读 GGUF（2~8 bit 的 K-quant 阶梯）。以 Qwen3-32B 为例：BF16 ≈ 65.5 GB、FP8 ≈ 34.3 GB、GGUF Q4_K_M ≈ 19.8 GB。如果你对比的是 BF16/FP8 对 Q4_K_M，那显存差的大头其实是**权重本身**，不是引擎。vLLM 没有 GGUF 的 K-quant 体系（GGUF 插件仍属实验性、未优化）。

## 4. 装不下时的行为差异

llama.cpp 默认 `--fit` 会自动降上下文、把放不下的层留在 CPU，MoE 还能用 `--cpu-moe` 只把专家权重放内存，因此显存可以压得很低（代价是速度）；vLLM 要求权重 + 至少一个满长请求必须塞进显存，否则直接启动失败，`--cpu-offload-gb` 只是应急方案。

## 5. 怎么调

- **想让 vLLM 少占显存**：`--max-model-len`、`--max-num-seqs`、`--gpu-memory-utilization` 调小，`--kv-cache-dtype fp8`，`--enforce-eager` 或缩减 `cudagraph_capture_sizes`；新版可用 `--kv-cache-memory` 精确指定 KV 字节数。代价是并发与吞吐下降。
- **想让 llama.cpp 更省**：`-c` 调小、`-np 1`、`-ctk/-ctv q8_0`、`-fa`、`-b/-ub` 调小、`-ngl` 部分卸载。

## 一句话总结

单用户/本地场景下 llama.cpp 的"按需定量 allocation"更省心省显存；多请求并发时，vLLM 圈下的那块显存正是它吞吐碾压的资本，两者是设计取舍而非优劣。
