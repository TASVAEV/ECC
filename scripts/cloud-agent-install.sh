#!/usr/bin/env bash
# cloud-agent-install.sh — idempotent environment bootstrap for Cursor Cloud Agents.
#
# Sets up both stacks in this repository:
#   * Node.js  — the ecc-universal harness plugin + the web capabilities dashboard.
#   * Python   — the src/llm provider-agnostic LLM abstraction package and its tests.
#
# Safe to run repeatedly: every step converges to the same state.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# --- System packages: Python venv support + Tk for the desktop dashboard ------
# Only touch apt when a required package is actually missing so reruns stay fast.
if command -v apt-get >/dev/null 2>&1; then
  missing_pkgs=()
  for pkg in python3-venv python3-tk; do
    dpkg -s "$pkg" >/dev/null 2>&1 || missing_pkgs+=("$pkg")
  done
  if [ "${#missing_pkgs[@]}" -gt 0 ]; then
    if command -v sudo >/dev/null 2>&1; then
      sudo apt-get update -qq
      sudo apt-get install -y -qq "${missing_pkgs[@]}"
    else
      apt-get update -qq
      apt-get install -y -qq "${missing_pkgs[@]}"
    fi
  fi
fi

# --- Node.js toolchain (package manager is pinned via package.json) -----------
corepack enable || true
corepack prepare yarn@4.9.2 --activate || true

# CI installs with npm and lifecycle scripts disabled; mirror that here.
npm ci --ignore-scripts --no-audit --no-fund

# --- Python: src/llm package + dev tooling (pytest, ruff, mypy) ---------------
if command -v python3 >/dev/null 2>&1; then
  python3 -m venv .venv
  # shellcheck disable=SC1091
  . .venv/bin/activate
  python -m pip install --upgrade pip -q
  pip install -e '.[dev]'
fi

echo "[ECC] Cloud Agent environment ready."
