#!/bin/bash
# SessionStart hook: install dependencies so Python tests/linters and
# Rust workspace tests can run in Claude Code on the web sessions.
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
    exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-$(pwd)}"

echo "[session-start] Installing Python runtime requirements..."
python3 -m pip install --quiet -r requirements.txt

echo "[session-start] Installing Python test + lint tooling..."
python3 -m pip install --quiet \
    pytest pytest-asyncio pytest-mock pytest-cov pytest-xdist \
    black flake8 mypy

if [ -d v2 ] && command -v cargo >/dev/null 2>&1; then
    echo "[session-start] Pre-fetching Rust workspace dependencies..."
    (cd v2 && cargo fetch) || echo "[session-start] cargo fetch failed (non-fatal)"
fi

echo "[session-start] Done."
