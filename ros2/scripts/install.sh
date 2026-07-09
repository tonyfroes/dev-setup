#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
CONFIG_FILE="$REPO_ROOT/ros2/config/distrobox.env"
SETUP_SCRIPT="$REPO_ROOT/ros2/distrobox/setup-inside.sh"

# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"
load_config "$CONFIG_FILE"

echo ""
echo "ROS 2 Humble - Setup Distrobox"
echo "Repositorio: $REPO_ROOT"

write_step "1/4 Verificando pre-requisitos"

if [[ "$(uname -s)" != "Linux" ]]; then
  write_err "Distrobox ROS 2 requer Linux ou WSL2."
  exit 1
fi

if ! install_podman_if_needed; then
  exit 1
fi

if ! install_distrobox; then
  exit 1
fi

ensure_user_groups

write_step "2/4 Criando container ${CONTAINER_NAME}"

if container_exists "$CONTAINER_NAME"; then
  write_warn "Container ${CONTAINER_NAME} ja existe."
else
  echo -e "${COLOR_CYAN}  Criando ${CONTAINER_NAME} (${CONTAINER_IMAGE})...${COLOR_RESET}"

  if ! distrobox create \
    --name "$CONTAINER_NAME" \
    --image "$CONTAINER_IMAGE" \
    --yes \
    --init \
    --additional-packages "sudo curl gnupg2 lsb-release locales"; then
    write_err "Falha ao criar container ${CONTAINER_NAME}."
    exit 1
  fi
  write_ok "Container ${CONTAINER_NAME} criado."
fi

write_step "3/4 Instalando ROS 2 ${ROS_DISTRO} no container"

if [[ ! -x "$SETUP_SCRIPT" ]]; then
  chmod +x "$SETUP_SCRIPT"
fi

if distrobox enter "$CONTAINER_NAME" -- \
  env ROS_DISTRO="$ROS_DISTRO" ROS_PACKAGE="$ROS_PACKAGE" bash "$SETUP_SCRIPT"; then
  write_ok "ROS 2 ${ROS_DISTRO} configurado."
else
  write_err "Falha ao configurar ROS 2 dentro do container."
  exit 1
fi

write_step "4/4 Resumo"
write_ok "Container: ${CONTAINER_NAME}"
write_ok "Imagem: ${CONTAINER_IMAGE}"
write_ok "ROS: ${ROS_PACKAGE}"
echo ""
echo "  Entrar: cd ros2/scripts && ./enter.sh"
echo "  Status: ./status.sh"
