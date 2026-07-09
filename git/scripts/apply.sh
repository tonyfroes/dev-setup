#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SOURCE="$REPO_ROOT/git/.gitconfig"
TARGET="$HOME/.gitconfig"

echo ""
echo "Git - Aplicar .gitconfig"

if [[ -f "$TARGET" ]]; then
  backup="$TARGET.backup.$(date +%Y%m%d-%H%M%S)"
  cp "$TARGET" "$backup"
  echo "  [OK] Backup: $backup"
fi

cp "$SOURCE" "$TARGET"
echo "  [OK] $TARGET"

if grep -qE 'SEU_NOME|seu.email@exemplo.com' "$TARGET"; then
  echo ""
  echo "  [AVISO] Edite name/email em git/.gitconfig e rode novamente."
fi
