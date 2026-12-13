#!/usr/bin/env bash
# =============================================================
#  一键部署 ComfyUI systemd 服务
#  自动替换用户名/路径 → 安装服务 → 开机自启 → 启动
#  用法：bash deploy_comfyui_service.sh
# =============================================================
set -euo pipefail

echo ">> 检测当前用户 ..."
USER_NAME="$(whoami)"
INSTALL_DIR="${HOME}/comfyui-setup/ComfyUI"

echo "   用户名: ${USER_NAME}"
echo "   安装目录: ${INSTALL_DIR}"

# ---------- 1. 确认目录存在 ----------
if [ ! -f "${INSTALL_DIR}/main.py" ]; then
  echo "!! 未找到 ${INSTALL_DIR}/main.py"
  echo "!! 请先运行 setup_comfyui.sh 安装 ComfyUI"
  exit 1
fi

# ---------- 2. 定位服务模板 ----------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="${SCRIPT_DIR}/comfyui.service"
if [ ! -f "${SRC}" ]; then
  echo "!! 未找到 comfyui.service 模板（需与本脚本放在同一目录）"
  exit 1
fi

# ---------- 3. 替换占位符 ----------
TMP="$(mktemp)"
sed \
  -e "s|YOUR_USERNAME|${USER_NAME}|g" \
  -e "s|/home/YOUR_USERNAME|${HOME}|g" \
  "${SRC}" > "${TMP}"
echo ">> 已替换用户名和路径"

echo ">> 生成的服务文件内容："
echo "---------------------------------"
cat "${TMP}"
echo "---------------------------------"

# ---------- 4. 安装服务 ----------
echo ">> 安装 systemd 服务 ..."
sudo cp "${TMP}" /etc/systemd/system/comfyui.service
rm -f "${TMP}"

# ---------- 5. 重载 + 开机自启 + 启动 ----------
echo ">> 重载 systemd 配置 ..."
sudo systemctl daemon-reload

echo ">> 设置开机自启并启动 ..."
sudo systemctl enable --now comfyui

# ---------- 6. 状态检查 ----------
echo ""
echo "============================================================"
echo "  部署完成！当前服务状态："
echo "============================================================"
sudo systemctl status comfyui --no-pager || true
echo ""
echo ">> 常用命令："
echo "   sudo systemctl restart comfyui       # 重启"
echo "   sudo systemctl stop comfyui          # 停止"
echo "   journalctl -u comfyui -f             # 实时日志"
echo ""
echo ">> 远程访问（在你自己电脑上执行）："
echo "   ssh -L 8188:localhost:8188 ${USER_NAME}@<服务器IP>"
echo "   然后浏览器打开 http://localhost:8188"
echo "============================================================"
