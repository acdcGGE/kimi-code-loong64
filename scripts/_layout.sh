#!/usr/bin/env bash
# 布局：配方仓库独立存放；上游源码树由 fetch-upstream.sh 放到 $KIMI_ROOT（默认 recipes/kimi-code）。
set -euo pipefail
_LAYOUT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

resolve_port_root() { cd "$_LAYOUT_DIR/.." && pwd; }

resolve_kimi_root() {
  if [[ -n "${KIMI_ROOT:-}" ]]; then printf '%s\n' "$KIMI_ROOT"; return; fi
  local port_root
  port_root="$(resolve_port_root)"
  printf '%s\n' "$(cd "$port_root/.." && pwd)/kimi-code"
}
