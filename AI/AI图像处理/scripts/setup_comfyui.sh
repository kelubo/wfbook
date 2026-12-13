#!/usr/bin/env bash
# =============================================================
#  ComfyUI + FLUX.1-dev 一键安装脚本（Linux / NVIDIA RTX A6000）
#  用途：本地裸体/人体图像 inpainting（去衣服）
#  用法：bash setup_comfyui.sh
# =============================================================
set -euo pipefail

INSTALL_DIR="${HOME}/comfyui-setup"
HF_ENDPOINT="${HF_ENDPOINT:-https://huggingface.co}"   # 国内可改为 https://hf-mirror.com
echo ">> HuggingFace endpoint: ${HF_ENDPOINT}"

# ---------- 0. 检查 GPU ----------
echo ">> 检查 NVIDIA GPU ..."
nvidia-smi || { echo "未检测到 GPU 驱动，请先安装 CUDA 驱动"; exit 1; }

# ---------- 1. 安装 ComfyUI ----------
mkdir -p "${INSTALL_DIR}"
cd "${INSTALL_DIR}"
if [ ! -d "ComfyUI" ]; then
  echo ">> 克隆 ComfyUI ..."
  git clone https://github.com/comfyanonymous/ComfyUI.git
fi
cd ComfyUI

# ---------- 2. Python 虚拟环境 ----------
if [ ! -d "venv" ]; then
  echo ">> 创建 Python 虚拟环境 ..."
  python3 -m venv venv
fi
source venv/bin/activate

echo ">> 安装依赖 ..."
pip install --upgrade pip
pip install -r requirements.txt

# 安装匹配 CUDA 12.1 的 PyTorch（fp16 全精度，A6000 48G 无需量化）
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121

# 下载模型所需的 huggingface 工具
pip install -U "huggingface_hub[cli]"

# ---------- 3. 下载模型 ----------
CKPT="models/checkpoints"
CLIP="models/clip"
VAE="models/vae"
CN="models/controlnet"
LORA="models/loras"
mkdir -p "${CKPT}" "${CLIP}" "${VAE}" "${CN}" "${LORA}"

echo ">> 下载 FLUX.1-dev (fp16, ~23GB) ..."
hf download black-forest-labs/FLUX.1-dev flux1-dev-fp16.safetensors \
  --local-dir "${CKPT}" --hf-endpoint "${HF_ENDPOINT}" || \
hf download "black-forest-labs/FLUX.1-dev" \
  --include "flux1-dev-fp16.safetensors" --local-dir "${CKPT}" --hf-endpoint "${HF_ENDPOINT}"

echo ">> 下载文本编码器 (T5-XXL + CLIP-L) ..."
hf download comfyanonymous/flux_text_encoders \
  --include "t5xxl_fp16.safetensors" "clip_l.safetensors" \
  --local-dir "${CLIP}" --hf-endpoint "${HF_ENDPOINT}"

echo ">> 下载 VAE (ae.safetensors) ..."
hf download black-forest-labs/FLUX.1-dev \
  --include "ae.safetensors" --local-dir "${VAE}" --hf-endpoint "${HF_ENDPOINT}"

# ---------- 4.（可选）ControlNet 深度图（锁住身材结构） ----------
read -r -p ">> 是否下载 FLUX 深度 ControlNet（锁住身材，推荐）? [Y/n] " REPLY
REPLY="${REPLY:-Y}"
if [[ "${REPLY}" == [Yy]* ]]; then
  echo ">> 下载 FLUX 深度 ControlNet ..."
  # 与 comfyui_inpaint_nude.json 中 ControlNetLoader 节点对应的模型
  hf download hzgkcsdk/flux_controlnet_depth \
    --include "*.safetensors" --local-dir "${CN}" --hf-endpoint "${HF_ENDPOINT}" \
    || true
  # 下载后请把文件名重命名为 controlnet-depth-flux.safetensors，
  # 或在 ComfyUI 里手动选择实际文件名即可。
  echo ">> 提示：ComfyUI 里 ControlNetLoader 节点若找不到模型，"
  echo "   请下拉选择实际下载的文件名（或重命名为 controlnet-depth-flux.safetensors）。"
fi

# ---------- 5. 完成 ----------
echo ""
echo "============================================================"
echo "  安装完成！启动方式："
echo "============================================================"
echo "  cd ${INSTALL_DIR}/ComfyUI"
echo "  source venv/bin/activate"
echo "  python main.py"
echo ""
echo "  浏览器打开 http://localhost:8188"
echo "  把 comfyui_inpaint_nude.json 拖进画布即可用。"
echo ""
echo "  提示词已内置（nude / natural skin / studio lighting）。"
echo "  用 BrushMaskEditor 节点把衣服区域涂白 → 点 Queue 生成。"
echo "============================================================"
