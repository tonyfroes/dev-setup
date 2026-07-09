#!/usr/bin/env bash
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

declare -a STEPS=(
  "Git|$REPO_ROOT/git/scripts/apply.sh"
  "Terminal|$REPO_ROOT/terminal/scripts/apply.sh"
  "VS Code / Cursor|$REPO_ROOT/vscode/scripts/apply.sh"
  "Extensoes|$REPO_ROOT/vscode/scripts/install-extensions.sh"
  "Python|$REPO_ROOT/python/scripts/setup.sh"
)

failed=()

echo ""
echo "Dev Setup - Aplicar todas as configs"
echo "Repositorio: $REPO_ROOT"

for step in "${STEPS[@]}"; do
  name="${step%%|*}"
  script="${step#*|}"

  echo ""
  echo "==> $name"

  if [[ ! -f "$script" ]]; then
    echo "  [ERRO] Script nao encontrado: $script"
    failed+=("$name")
    continue
  fi

  bash "$script" || failed+=("$name")
done

echo ""
echo "==> Resumo"

if [[ ${#failed[@]} -eq 0 ]]; then
  echo "  [OK] Todas as etapas concluidas."
else
  echo "  [ERRO] Falhas em: ${failed[*]}"
  exit 1
fi
