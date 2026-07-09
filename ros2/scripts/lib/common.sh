#!/usr/bin/env bash

COLOR_YELLOW='\033[1;33m'
COLOR_GREEN='\033[0;32m'
COLOR_CYAN='\033[0;36m'
COLOR_RED='\033[0;31m'
COLOR_GRAY='\033[0;90m'
COLOR_DARK_YELLOW='\033[0;33m'
COLOR_RESET='\033[0m'

write_step() {
  echo ""
  echo -e "${COLOR_YELLOW}==> $1${COLOR_RESET}"
}

write_ok() {
  echo -e "${COLOR_GREEN}  [OK] $1${COLOR_RESET}"
}

write_warn() {
  echo -e "${COLOR_DARK_YELLOW}  [AVISO] $1${COLOR_RESET}"
}

write_err() {
  echo -e "${COLOR_RED}  [ERRO] $1${COLOR_RESET}"
}

write_detail() {
  echo -e "${COLOR_GRAY}    $1${COLOR_RESET}"
}

load_config() {
  local config_file="$1"
  # shellcheck source=/dev/null
  source "$config_file"
}

detect_container_manager() {
  if command -v podman >/dev/null 2>&1; then
    echo "podman"
    return 0
  fi
  if command -v docker >/dev/null 2>&1; then
    echo "docker"
    return 0
  fi
  echo ""
  return 1
}

container_exists() {
  local name="$1"
  distrobox list 2>/dev/null | awk '{print $1}' | grep -qx "$name"
}

container_running() {
  local name="$1"
  distrobox list 2>/dev/null | grep -w "$name" | grep -q "Up"
}

install_distrobox() {
  if command -v distrobox >/dev/null 2>&1; then
    write_ok "distrobox: $(distrobox --version 2>/dev/null | head -n1)"
    return 0
  fi

  write_step "Instalando distrobox"
  if ! command -v apt-get >/dev/null 2>&1; then
    write_err "distrobox nao encontrado e apt indisponivel."
    return 1
  fi

  sudo apt-get update -qq
  sudo apt-get install -y -qq distrobox
  write_ok "distrobox instalado"
}

install_podman_if_needed() {
  local manager
  manager="$(detect_container_manager || true)"

  if [[ -n "$manager" ]]; then
    write_ok "container manager: $manager"
    if [[ "$manager" == "docker" ]]; then
      export DBX_CONTAINER_MANAGER=docker
    fi
    return 0
  fi

  write_step "Instalando podman"
  sudo apt-get update -qq
  sudo apt-get install -y -qq podman
  write_ok "podman instalado"
}

ensure_user_groups() {
  if groups "$USER" | grep -qE '\b(docker|podman)\b'; then
    return 0
  fi

  if getent group docker >/dev/null 2>&1; then
    write_warn "Usuario fora do grupo docker. Rode: sudo usermod -aG docker $USER"
    write_warn "Reinicie a sessao apos adicionar ao grupo."
  fi
}
