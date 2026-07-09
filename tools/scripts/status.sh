#!/usr/bin/env bash

commands=(
  "git"
  "node"
  "npm"
  "python3"
  "uv"
  "docker"
  "distrobox"
  "code"
  "cursor"
  "oh-my-posh"
)

echo ""
echo "Dev Setup - Status das ferramentas"

for cmd in "${commands[@]}"; do
  if command -v "$cmd" >/dev/null 2>&1; then
    ver="$("$cmd" --version 2>&1 | head -n 1)"
    echo "  [OK] $cmd $ver"
  else
    echo "  [--] $cmd nao encontrado"
  fi
done
