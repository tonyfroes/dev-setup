#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
EXTENSIONS_FILE="$REPO_ROOT/vscode/extensions.json"

declare -A EDITORS=(
  ["VS Code"]="code"
  ["Cursor"]="cursor"
)

mapfile -t EXTENSIONS < <(python3 - "$EXTENSIONS_FILE" <<'PY'
import json, sys
for ext in json.load(open(sys.argv[1]))["recommendations"]:
    print(ext)
PY
)

echo ""
echo "Instalando ${#EXTENSIONS[@]} extensao(oes)..."

for name in "VS Code" "Cursor"; do
  cmd="${EDITORS[$name]}"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "  [AVISO] $name nao encontrado no PATH"
    continue
  fi

  echo ""
  echo "  $name:"
  for id in "${EXTENSIONS[@]}"; do
    echo "    Instalando $id..."
    if "$cmd" --install-extension "$id" --force >/dev/null 2>&1; then
      echo "    [OK] $id"
    else
      echo "    [ERRO] $id"
    fi
  done
done
