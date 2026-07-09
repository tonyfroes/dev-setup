#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
TERMINAL_DIR="$REPO_ROOT/terminal"
SNIPPET="$TERMINAL_DIR/shell/.bashrc.snippet"
MARKER="# dev-setup terminal"

echo ""
echo "Terminal - Aplicar configs"

if [[ -f "$HOME/.bashrc" ]] && grep -q "$MARKER" "$HOME/.bashrc"; then
  echo "  [AVISO] Snippet ja presente em ~/.bashrc"
else
  snippet_content="$(sed "s|__DEV_SETUP_ROOT__|$REPO_ROOT|g" "$SNIPPET")"
  {
    echo ""
    echo "$MARKER"
    echo "$snippet_content"
  } >> "$HOME/.bashrc"
  echo "  [OK] Snippet adicionado ao ~/.bashrc"
fi

if command -v oh-my-posh >/dev/null 2>&1; then
  echo "  [OK] Oh My Posh disponivel"
else
  echo "  [AVISO] Oh My Posh nao encontrado - rode linux/scripts/install.sh"
fi

echo ""
echo "Reinicie o terminal: source ~/.bashrc"
