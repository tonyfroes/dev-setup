#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
CONFIG_PATH="$REPO_ROOT/linux/config/packages.json"
DISTRO_LABEL="${DEV_SETUP_DISTRO:-linux}"

# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

echo ""
echo "Dev Setup - Atualizacao ($DISTRO_LABEL)"
echo "Repositorio: $REPO_ROOT"

write_step "1/4 Verificando pre-requisitos"
if ! check_prerequisites; then
  exit 1
fi

write_step "2/4 Atualizando repositorio dev-setup"
if ! pull_repo "$REPO_ROOT"; then
  exit 1
fi

mapfile -t PACKAGE_LINES < <(load_dev_packages "$CONFIG_PATH")
if [[ ${#PACKAGE_LINES[@]} -eq 0 ]]; then
  write_err "Nenhum pacote carregado de packages.json."
  exit 1
fi
write_ok "${#PACKAGE_LINES[@]} pacote(s) de dev carregado(s) de packages.json."

write_step "3/4 Atualizando pacotes de dev"
init_results

line=""
id=""
type=""
packages=""
for line in "${PACKAGE_LINES[@]}"; do
  IFS='|' read -r id type packages <<< "$line"
  process_package upgrade "$id" "$type" "$packages"
done

write_run_summary "4/4 Resumo da atualizacao"
