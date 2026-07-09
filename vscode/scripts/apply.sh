#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SOURCE_DIR="$REPO_ROOT/vscode"

declare -A TARGETS=(
  ["VS Code"]="$HOME/.config/Code/User"
  ["Cursor"]="$HOME/.config/Cursor/User"
)

echo ""
echo "VS Code / Cursor - Aplicar configs"

for name in "VS Code" "Cursor"; do
  target="${TARGETS[$name]}"
  if [[ ! -d "$target" ]]; then
    echo "  [AVISO] $name nao encontrado: $target"
    continue
  fi

  cp "$SOURCE_DIR/settings.json" "$target/settings.json"
  cp "$SOURCE_DIR/extensions.json" "$target/extensions.json"
  echo "  [OK] $name"
done

echo ""
echo "Para instalar extensoes: ./install-extensions.sh"
