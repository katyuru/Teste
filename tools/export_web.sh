#!/usr/bin/env bash
# Gera a versão web do jogo em build/web/.
# Uso: bash tools/export_web.sh   (variável opcional: GODOT)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-$HOME/.local/godot/godot}"
OUT="$ROOT/build/web"

rm -rf "$OUT"
mkdir -p "$OUT"
"$GODOT" --headless --path "$ROOT/game" --export-release "Web" "$OUT/index.html"

for file in index.html index.js index.wasm index.pck; do
  if [ ! -f "$OUT/$file" ]; then
    echo "❌ A exportação não gerou $file."
    exit 1
  fi
done
ls -la "$OUT"
echo "✅ Versão web gerada em build/web/"
