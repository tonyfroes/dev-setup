#!/usr/bin/env bash
export DEV_SETUP_DISTRO="zorin"
exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/install.sh" "$@"
