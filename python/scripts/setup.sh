#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
TOOLS_FILE="$REPO_ROOT/python/tools.txt"

echo ""
echo "Python - Setup com uv"

if ! command -v uv >/dev/null 2>&1; then
  echo "  Instalando uv..."
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi

if ! command -v uv >/dev/null 2>&1; then
  echo "  [ERRO] uv nao encontrado apos instalacao. Reinicie o terminal."
  exit 1
fi

echo "  uv: $(uv --version)"

while IFS= read -r tool || [[ -n "$tool" ]]; do
  tool="${tool%%#*}"
  tool="$(echo "$tool" | xargs)"
  [[ -z "$tool" ]] && continue

  echo "  Instalando $tool..."
  if uv tool install "$tool" --force >/dev/null 2>&1; then
    echo "  [OK] $tool"
  else
    echo "  [ERRO] $tool"
  fi
done < "$TOOLS_FILE"

echo ""
echo "  [OK] Setup concluido"
echo "  Novo projeto: uv init nome && cd nome && uv add pacote"
