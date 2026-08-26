#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

corepack enable
corepack prepare yarn@4.9.2 --activate

npm ci --ignore-scripts

if command -v python3 >/dev/null 2>&1; then
  python3 -m pip install --user -e '.[dev]'
fi
