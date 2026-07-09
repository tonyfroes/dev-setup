#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
CONFIG_FILE="$REPO_ROOT/ros2/config/distrobox.env"

# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"
load_config "$CONFIG_FILE"

if ! command -v distrobox >/dev/null 2>&1; then
  write_err "distrobox nao encontrado. Rode ./install.sh"
  exit 1
fi

if ! container_exists "$CONTAINER_NAME"; then
  write_err "Container ${CONTAINER_NAME} nao existe. Rode ./install.sh"
  exit 1
fi

manager="$(detect_container_manager || true)"
[[ "$manager" == "docker" ]] && export DBX_CONTAINER_MANAGER=docker

if [[ $# -eq 0 ]]; then
  distrobox enter "$CONTAINER_NAME" -- bash -l
else
  distrobox enter "$CONTAINER_NAME" -- "$@"
fi
