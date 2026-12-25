#!/usr/bin/env bash
# 修复 nouveau 抢占 NVIDIA GPU 导致 nvidia-smi 无法与驱动通信的问题
# 适用：Ubuntu + nouveau 已加载 + dmesg 出现 "GPU ... is already bound to nouveau"
# 用法：sudo bash fix_nouveau_and_nvidia.sh [--verify]
# 说明：不会自动重启，避免远程 SSH 会话中断；修复后请手动 sudo reboot，再运行 --verify

set -euo pipefail

BLACKLIST="/etc/modprobe.d/blacklist-nouveau.conf"
VERIFY_ONLY=0
if [[ "${1:-}" == "--verify" ]]; then
    VERIFY_ONLY=1
fi

info()  { printf '\033[1;32m[INFO]\033[0m %s\n' "$*"; }
warn()  { printf '\033[1;33m[WARN]\033[0m %s\n' "$*"; }
error() { printf '\033[1;31m[ERR ]\033[0m %s\n' "$*" >&2; }

if [[ "$(id -u)" -ne 0 ]]; then
    error "请以 root 或 sudo 运行：$0"
    exit 1
fi

if [[ "$VERIFY_ONLY" -eq 1 ]]; then
    info "重启后验收"
    printf '内核: %s\n' "$(uname -r)"
    printf 'lspci:\n'; lspci -nn | grep -iE 'nvidia|10de' || true
    printf '已加载模块:\n'; lsmod | grep -E 'nvidia|nouveau' || true
    printf '设备节点:\n'; ls -l /dev/nvidia* 2>&1 || true
    printf '驱动版本:\n'; cat /proc/driver/nvidia/version 2>&1 || true
    if lsmod | grep -q '^nouveau'; then
        error "nouveau 仍在加载，请确认 blacklist 已生效且已执行 update-initramfs -u 并重启"
        exit 2
    fi
    if ! lsmod | grep -q '^nvidia'; then
        error "nvidia 模块未加载，请检查 Secure Boot / DKMS / 内核头文件后重装驱动"
        exit 3
    fi
    if ! nvidia-smi; then
        error "nvidia-smi 仍失败，请检查 dmesg -T | grep -iE 'nvidia|NVRM'"
        exit 4
    fi
    info "驱动已恢复"
    nvidia-smi --query-gpu=name,memory.total,compute_cap,power.limit --format=csv
    exit 0
fi

info "第一步：环境检查"
KREL="$(uname -r)"
printf '内核: %s\n' "$KREL"
if ! lspci -nn | grep -qiE 'nvidia|10de'; then
    error "lspci 未发现 NVIDIA 设备，请先排查 BIOS / PCIe / 供电"
    exit 1
fi
lspci -nn | grep -iE 'nvidia|10de'

if command -v mokutil >/dev/null 2>&1; then
    SB="$(mokutil --sb-state 2>/dev/null || true)"
    printf 'Secure Boot: %s\n' "${SB:-未知}"
    if echo "$SB" | grep -qi 'enabled'; then
        warn "Secure Boot 已启用：若 DKMS 自签名模块未注册 MOK，会导致 nvidia 模块被拒绝加载。"
        warn "建议使用 ubuntu-drivers install（自动选签名驱动），或进 BIOS 关闭 Secure Boot。"
    fi
fi

info "第二步：屏蔽 nouveau 并重建 initramfs"
if [[ -f "$BLACKLIST" ]]; then
    cp -a "$BLACKLIST" "${BLACKLIST}.bak.$(date +%Y%m%d%H%M%S)"
    warn "已备份原配置：${BLACKLIST}.bak.*"
fi
cat > "$BLACKLIST" <<'EOF'
blacklist nouveau
options nouveau modeset=0
EOF
cat "$BLACKLIST"
update-initramfs -u
info "initramfs 已更新（必须重启后 blacklist 才在内核启动阶段生效）"

info "第三步：确保内核头文件与 NVIDIA 驱动模块可用"
DEBIAN_FRONTEND=noninteractive apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y "linux-headers-${KREL}" build-essential

DRV_PKG="$(dpkg-query -W -f='${binary:Package}\n' 'nvidia-driver-*' 2>/dev/null \
    | sort -V | tail -n1 || true)"
if [[ -n "$DRV_PKG" ]]; then
    info "检测到已装驱动包：${DRV_PKG}，执行重装以重建内核模块（保留原分支，如 -open）"
    DEBIAN_FRONTEND=noninteractive apt-get install -y --reinstall "$DRV_PKG"
else
    warn "未检测到 nvidia-driver-* 包，改用 ubuntu-drivers install 自动选型"
    DEBIAN_FRONTEND=noninteractive apt-get install -y ubuntu-drivers-common
    ubuntu-drivers install
fi

info "修复完成。请手动重启（不自动重启以免 SSH 断连）："
echo "    sudo reboot"
info "重启后运行验收："
echo "    sudo bash $0 --verify"
echo "    nvidia-smi"
