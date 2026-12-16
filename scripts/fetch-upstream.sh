#!/usr/bin/env bash
# 获取 Clean 上游源码树到 $KIMI_ROOT（默认 recipes/kimi-code），固定到 versions.env 的提交。
# 源码树不入本配方仓库；已存在则校验提交，不覆盖本地改动。
set -euo pipefail
PORT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$PORT_ROOT/scripts/_layout.sh"
source "$PORT_ROOT/versions.env"
KIMI_ROOT="$(resolve_kimi_root)"

if [[ -e "$KIMI_ROOT" && ! -d "$KIMI_ROOT/.git" ]]; then
  echo "[fetch] $KIMI_ROOT 已存在且非 git 仓库，拒绝覆盖" >&2; exit 1
fi
if [[ -d "$KIMI_ROOT/.git" ]]; then
  head="$(git -C "$KIMI_ROOT" rev-parse HEAD)"
  echo "[fetch] 已存在: $KIMI_ROOT @ ${head:0:12}"
  [[ "$head" == "$KIMI_REF" ]] || echo "[warn] HEAD 与配方固定提交 ${KIMI_REF:0:12} 不同，补丁锚点可能漂移"
  exit 0
fi

mkdir -p "$(dirname "$KIMI_ROOT")"
echo "[fetch] $KIMI_UPSTREAM -> $KIMI_ROOT"
git clone --filter=blob:none "$KIMI_UPSTREAM" "$KIMI_ROOT"
git -C "$KIMI_ROOT" checkout --detach "$KIMI_REF"
echo "[fetch] HEAD=$(git -C "$KIMI_ROOT" rev-parse HEAD)"
echo "[fetch] CLI=$(grep -m1 '\"version\"' "$KIMI_ROOT/apps/kimi-code/package.json")"
echo "[fetch] Desktop=$(grep -m1 '\"version\"' "$KIMI_ROOT/apps/desktop/package.json")"
