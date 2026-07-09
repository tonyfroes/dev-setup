#!/usr/bin/env bash

COLOR_YELLOW='\033[1;33m'
COLOR_GREEN='\033[0;32m'
COLOR_CYAN='\033[0;36m'
COLOR_RED='\033[0;31m'
COLOR_GRAY='\033[0;90m'
COLOR_DARK_YELLOW='\033[0;33m'
COLOR_RESET='\033[0m'

RESULTS_SUCCESS=()
RESULTS_SKIPPED=()
RESULTS_FAILED=()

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

init_results() {
  RESULTS_SUCCESS=()
  RESULTS_SKIPPED=()
  RESULTS_FAILED=()
}

record_success() {
  RESULTS_SUCCESS+=("$1")
}

record_skipped() {
  RESULTS_SKIPPED+=("$1")
}

record_failed() {
  RESULTS_FAILED+=("$1|$2|$3")
}

load_dev_packages() {
  local config_path="$1"

  if [[ ! -f "$config_path" ]]; then
    write_err "Arquivo de pacotes nao encontrado: $config_path"
    return 1
  fi

  if ! command -v python3 >/dev/null 2>&1; then
    write_err "python3 nao encontrado. Instale python3 para ler packages.json."
    return 1
  fi

  python3 - "$config_path" <<'PY'
import json
import sys

path = sys.argv[1]
with open(path, encoding="utf-8") as fh:
    data = json.load(fh)

dev = data.get("dev") or []
if not dev:
    raise SystemExit("Nenhum pacote definido em 'dev'")

for item in dev:
    packages = ",".join(item.get("packages") or [])
    print(f"{item['id']}|{item['type']}|{packages}")
PY
}

check_prerequisites() {
  local missing=0

  for cmd in apt-get curl sudo python3; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      write_err "Comando obrigatorio nao encontrado: $cmd"
      missing=1
    fi
  done

  if [[ $missing -eq 1 ]]; then
    return 1
  fi

  write_ok "apt, curl, sudo e python3 disponiveis."
  return 0
}

apt_packages_installed() {
  local pkg
  for pkg in "$@"; do
    if ! dpkg -s "$pkg" >/dev/null 2>&1; then
      return 1
    fi
  done
  return 0
}

run_apt_action() {
  local action="$1"
  local id="$2"
  shift 2
  local packages=("$@")
  local output
  local code

  if [[ ${#packages[@]} -eq 0 ]]; then
    write_err "$id - nenhum pacote apt definido."
    record_failed "$id" "$action" "lista apt vazia"
    return 1
  fi

  if [[ "$action" == "install" ]] && apt_packages_installed "${packages[@]}"; then
    write_warn "$id - ja instalado (${packages[*]})."
    record_skipped "$id"
    return 0
  fi

  echo -e "${COLOR_CYAN}  ${action^} $id (${packages[*]})...${COLOR_RESET}"

  if [[ "$action" == "install" ]]; then
    output="$(sudo apt-get update 2>&1 && sudo apt-get install -y "${packages[@]}" 2>&1)"
  else
    output="$(sudo apt-get update 2>&1 && sudo apt-get install -y --only-upgrade "${packages[@]}" 2>&1)"
  fi
  code=$?

  if [[ $code -eq 0 ]]; then
    write_ok "$id - $action concluido."
    record_success "$id"
    return 0
  fi

  write_err "$id - falhou (codigo $code)."
  while IFS= read -r line; do
    [[ -n "$line" ]] && write_detail "$line"
  done <<< "$output"
  record_failed "$id" "$action" "$code"
  return 1
}

install_nodejs() {
  local action="$1"
  local id="nodejs-lts"

  if command -v node >/dev/null 2>&1; then
    if [[ "$action" == "upgrade" ]]; then
      echo -e "${COLOR_CYAN}  Atualizando $id...${COLOR_RESET}"
      local output code
      output="$(sudo apt-get update 2>&1 && sudo apt-get install -y --only-upgrade nodejs 2>&1)"
      code=$?
      if [[ $code -eq 0 ]]; then
        write_ok "$id - atualizado ($(node -v))."
        record_success "$id"
        return 0
      fi
      write_err "$id - falha ao atualizar (codigo $code)."
      record_failed "$id" "$action" "$code"
      return 1
    fi

    write_warn "$id - ja instalado ($(node -v))."
    record_skipped "$id"
    return 0
  fi

  echo -e "${COLOR_CYAN}  Instalando $id...${COLOR_RESET}"
  local output code
  output="$(
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash - 2>&1 &&
      sudo apt-get install -y nodejs 2>&1
  )"
  code=$?

  if [[ $code -eq 0 ]]; then
    write_ok "$id - instalado ($(node -v))."
    record_success "$id"
    return 0
  fi

  write_err "$id - falhou (codigo $code)."
  while IFS= read -r line; do
    [[ -n "$line" ]] && write_detail "$line"
  done <<< "$output"
  record_failed "$id" "$action" "$code"
  return 1
}

install_docker() {
  local action="$1"
  local id="docker"

  if command -v docker >/dev/null 2>&1; then
    if [[ "$action" == "upgrade" ]]; then
      echo -e "${COLOR_CYAN}  Atualizando $id...${COLOR_RESET}"
      local output code
      output="$(sudo apt-get update 2>&1 && sudo apt-get install -y --only-upgrade docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin 2>&1)"
      code=$?
      if [[ $code -eq 0 ]]; then
        write_ok "$id - atualizado ($(docker --version))."
        record_success "$id"
        return 0
      fi
      write_warn "$id - upgrade via apt falhou; tentando reinstalar repositorio oficial."
    else
      write_warn "$id - ja instalado ($(docker --version))."
      record_skipped "$id"
      return 0
    fi
  fi

  echo -e "${COLOR_CYAN}  Instalando $id...${COLOR_RESET}"
  local output code
  output="$(curl -fsSL https://get.docker.com | sudo sh 2>&1)"
  code=$?

  if [[ $code -eq 0 ]]; then
    sudo usermod -aG docker "$USER" >/dev/null 2>&1 || true
    write_ok "$id - instalado. Reinicie a sessao para usar docker sem sudo."
    record_success "$id"
    return 0
  fi

  write_err "$id - falhou (codigo $code)."
  while IFS= read -r line; do
    [[ -n "$line" ]] && write_detail "$line"
  done <<< "$output"
  record_failed "$id" "$action" "$code"
  return 1
}

install_vscode() {
  local action="$1"
  local id="vscode"

  if command -v code >/dev/null 2>&1; then
    if [[ "$action" == "upgrade" ]]; then
      run_apt_action upgrade "$id" code
      return $?
    fi
    write_warn "$id - ja instalado."
    record_skipped "$id"
    return 0
  fi

  echo -e "${COLOR_CYAN}  Instalando $id...${COLOR_RESET}"
  local output code

  if [[ ! -f /usr/share/keyrings/microsoft.gpg ]]; then
    wget -qO- https://packages.microsoft.com/keys/microsoft.asc |
      gpg --dearmor | sudo tee /usr/share/keyrings/microsoft.gpg >/dev/null
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/code stable main" |
      sudo tee /etc/apt/sources.list.d/vscode.list >/dev/null
  fi

  output="$(sudo apt-get update 2>&1 && sudo apt-get install -y code 2>&1)"
  code=$?

  if [[ $code -eq 0 ]]; then
    write_ok "$id - instalado."
    record_success "$id"
    return 0
  fi

  write_err "$id - falhou (codigo $code)."
  while IFS= read -r line; do
    [[ -n "$line" ]] && write_detail "$line"
  done <<< "$output"
  record_failed "$id" "$action" "$code"
  return 1
}

install_cursor() {
  local action="$1"
  local id="cursor"

  ensure_cursor_apt_repo() {
    if [[ -f /etc/apt/sources.list.d/cursor.sources ]]; then
      return 0
    fi

    curl -fsSL https://downloads.cursor.com/keys/anysphere.asc |
      sudo gpg --dearmor --yes -o /usr/share/keyrings/anysphere.gpg

    local arch
    arch="$(dpkg --print-architecture)"
    printf '%s\n' \
      'Types: deb' \
      'URIs: https://downloads.cursor.com/aptrepo' \
      'Suites: stable' \
      'Components: main' \
      "Architectures: ${arch}" \
      'Signed-By: /usr/share/keyrings/anysphere.gpg' |
      sudo tee /etc/apt/sources.list.d/cursor.sources >/dev/null
  }

  if command -v cursor >/dev/null 2>&1 || dpkg -s cursor >/dev/null 2>&1; then
    if [[ "$action" == "upgrade" ]]; then
      run_apt_action upgrade "$id" cursor
      return $?
    fi
    write_warn "$id - ja instalado."
    record_skipped "$id"
    return 0
  fi

  echo -e "${COLOR_CYAN}  Instalando $id...${COLOR_RESET}"
  local output code

  if ! ensure_cursor_apt_repo; then
    write_err "$id - falha ao configurar repositorio apt."
    record_failed "$id" "$action" "repo apt"
    return 1
  fi

  output="$(sudo apt-get update 2>&1 && sudo apt-get install -y cursor 2>&1)"
  code=$?

  if [[ $code -eq 0 ]]; then
    write_ok "$id - instalado."
    record_success "$id"
    return 0
  fi

  write_err "$id - falhou (codigo $code)."
  while IFS= read -r line; do
    [[ -n "$line" ]] && write_detail "$line"
  done <<< "$output"
  record_failed "$id" "$action" "$code"
  return 1
}

install_oh_my_posh() {
  local action="$1"
  local id="oh-my-posh"
  local bin_dir="${HOME}/.local/bin"

  mkdir -p "$bin_dir"

  if command -v oh-my-posh >/dev/null 2>&1; then
    if [[ "$action" == "upgrade" ]]; then
      echo -e "${COLOR_CYAN}  Atualizando $id...${COLOR_RESET}"
    else
      write_warn "$id - ja instalado."
      record_skipped "$id"
      return 0
    fi
  else
    echo -e "${COLOR_CYAN}  Instalando $id...${COLOR_RESET}"
  fi

  local output code
  output="$(curl -s https://ohmyposh.dev/install.sh | bash -s -- -d "$bin_dir" 2>&1)"
  code=$?

  if [[ $code -eq 0 ]]; then
    write_ok "$id - $([[ "$action" == "upgrade" ]] && echo atualizado || echo instalado)."
    record_success "$id"
    return 0
  fi

  write_err "$id - falhou (codigo $code)."
  while IFS= read -r line; do
    [[ -n "$line" ]] && write_detail "$line"
  done <<< "$output"
  record_failed "$id" "$action" "$code"
  return 1
}

install_bruno() {
  local action="$1"
  local id="bruno"

  if command -v bruno >/dev/null 2>&1; then
    if [[ "$action" == "upgrade" ]]; then
      echo -e "${COLOR_CYAN}  Atualizando $id...${COLOR_RESET}"
    else
      write_warn "$id - ja instalado."
      record_skipped "$id"
      return 0
    fi
  else
    echo -e "${COLOR_CYAN}  Instalando $id...${COLOR_RESET}"
  fi

  local url deb="/tmp/bruno.deb" output code
  url="$(python3 - <<'PY'
import json
import urllib.request

data = json.load(urllib.request.urlopen("https://api.github.com/repos/usebruno/bruno/releases/latest"))
for asset in data.get("assets", []):
    name = asset["name"]
    if name.endswith(".deb") and "linux" in name.lower():
        print(asset["browser_download_url"])
        break
PY
)"

  if [[ -z "$url" ]]; then
    write_err "$id - URL do .deb nao encontrada no GitHub."
    record_failed "$id" "$action" "url nao encontrada"
    return 1
  fi

  output="$(
    curl -fsSL "$url" -o "$deb" 2>&1 &&
      sudo dpkg -i "$deb" 2>&1
  )"
  code=$?

  if [[ $code -ne 0 ]]; then
    output+=$'\n'"$(sudo apt-get install -f -y 2>&1)"
    code=$?
  fi

  if [[ $code -eq 0 ]]; then
    write_ok "$id - $([[ "$action" == "upgrade" ]] && echo atualizado || echo instalado)."
    record_success "$id"
    return 0
  fi

  write_err "$id - falhou (codigo $code)."
  while IFS= read -r line; do
    [[ -n "$line" ]] && write_detail "$line"
  done <<< "$output"
  record_failed "$id" "$action" "$code"
  return 1
}

process_package() {
  local action="$1"
  local id="$2"
  local type="$3"
  local packages_csv="$4"
  local -a packages=()

  if [[ -n "$packages_csv" ]]; then
    IFS=',' read -r -a packages <<< "$packages_csv"
  fi

  case "$type" in
    apt) run_apt_action "$action" "$id" "${packages[@]}" || true ;;
    nodejs) install_nodejs "$action" || true ;;
    docker) install_docker "$action" || true ;;
    vscode) install_vscode "$action" || true ;;
    cursor) install_cursor "$action" || true ;;
    oh-my-posh) install_oh_my_posh "$action" || true ;;
    bruno) install_bruno "$action" || true ;;
    *)
      write_err "$id - tipo desconhecido: $type"
      record_failed "$id" "$action" "tipo desconhecido"
      ;;
  esac
}

write_run_summary() {
  local title="$1"

  write_step "$title"
  echo -e "${COLOR_GREEN}  Sucesso:  ${#RESULTS_SUCCESS[@]}${COLOR_RESET}"
  echo -e "${COLOR_DARK_YELLOW}  Ignorado: ${#RESULTS_SKIPPED[@]}${COLOR_RESET}"

  if [[ ${#RESULTS_FAILED[@]} -gt 0 ]]; then
    echo -e "${COLOR_RED}  Falha:    ${#RESULTS_FAILED[@]}${COLOR_RESET}"
    echo ""
    echo -e "${COLOR_RED}  Pacotes com falha:${COLOR_RESET}"
    local entry id action code
    for entry in "${RESULTS_FAILED[@]}"; do
      IFS='|' read -r id action code <<< "$entry"
      echo -e "${COLOR_RED}    - $id ($action, codigo $code)${COLOR_RESET}"
    done
    exit 1
  fi

  echo -e "${COLOR_GRAY}  Falha:    0${COLOR_RESET}"
}

pull_repo() {
  local repo_root="$1"

  if ! command -v git >/dev/null 2>&1; then
    write_warn "git nao encontrado - pulando atualizacao do repositorio."
    return 0
  fi

  echo -e "${COLOR_CYAN}  Executando git pull...${COLOR_RESET}"

  local output code
  output="$(git -C "$repo_root" pull 2>&1)"
  code=$?

  if [[ $code -ne 0 ]]; then
    write_err "git pull falhou (codigo $code)."
    while IFS= read -r line; do
      [[ -n "$line" ]] && write_detail "$line"
    done <<< "$output"
    exit 1
  fi

  write_ok "$output"
}
