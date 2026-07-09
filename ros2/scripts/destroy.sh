#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
CONFIG_FILE="$REPO_ROOT/ros2/config/distrobox.env"

# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"
load_config "$CONFIG_FILE"

echo ""
echo "ROS 2 Humble - Remover container"

if ! container_exists "$CONTAINER_NAME"; then
  write_warn "Container ${CONTAINER_NAME} nao existe."
  exit 0
fi

read -r -p "Remover ${CONTAINER_NAME}? [s/N] " confirm
if [[ ! "$confirm" =~ ^[sS]$ ]]; then
  echo "Cancelado."
  exit 0
fi

distrobox stop "$CONTAINER_NAME" 2>/dev/null || true
distrobox rm "$CONTAINER_NAME" --force
write_ok "Container ${CONTAINER_NAME} removido."
