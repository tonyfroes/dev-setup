#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
CONFIG_FILE="$REPO_ROOT/ros2/config/distrobox.env"

# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"
load_config "$CONFIG_FILE"

echo ""
echo "ROS 2 Humble - Status"

manager="$(detect_container_manager || true)"
if [[ -n "$manager" ]]; then
  write_ok "Container manager: $manager"
else
  write_err "Nenhum podman/docker encontrado"
fi

if command -v distrobox >/dev/null 2>&1; then
  write_ok "distrobox: $(distrobox --version 2>/dev/null | head -n1)"
else
  write_err "distrobox nao instalado"
fi

if container_exists "$CONTAINER_NAME"; then
  write_ok "Container ${CONTAINER_NAME}: existe"
  if container_running "$CONTAINER_NAME"; then
    write_ok "Container ${CONTAINER_NAME}: rodando"
  else
    write_warn "Container ${CONTAINER_NAME}: parado"
  fi
else
  write_warn "Container ${CONTAINER_NAME}: nao criado"
fi

if container_exists "$CONTAINER_NAME"; then
  if distrobox enter "$CONTAINER_NAME" -- test -f "/opt/ros/${ROS_DISTRO}/setup.bash" 2>/dev/null; then
    version="$(distrobox enter "$CONTAINER_NAME" -- bash -lc "source /opt/ros/${ROS_DISTRO}/setup.bash && ros2 --version 2>/dev/null | head -n1" 2>/dev/null || true)"
    write_ok "ROS 2 ${ROS_DISTRO} instalado ${version:+( $version)}"
  else
    write_warn "ROS 2 ${ROS_DISTRO} nao instalado no container"
  fi
fi
