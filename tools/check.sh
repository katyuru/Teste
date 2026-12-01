#!/usr/bin/env bash
# Valida o projeto: importa os recursos e roda a cena principal sem tela por alguns segundos.
# Falha se aparecer qualquer erro de script ou do motor.
# Uso: bash tools/check.sh   (variáveis opcionais: GODOT, FRAMES)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-$HOME/.local/godot/godot}"
FRAMES="${FRAMES:-600}"
LOG_DIR="$(mktemp -d)"

echo "▶ Importando o projeto..."
if ! "$GODOT" --headless --path "$ROOT/game" --import >"$LOG_DIR/import.log" 2>&1; then
  cat "$LOG_DIR/import.log"
  echo "❌ A importação falhou."
  exit 1
fi

echo "▶ Rodando a cena principal por $FRAMES quadros, sem tela..."
if ! "$GODOT" --headless --path "$ROOT/game" --quit-after "$FRAMES" >"$LOG_DIR/run.log" 2>&1; then
  cat "$LOG_DIR/run.log"
  echo "❌ O jogo encerrou com erro."
  exit 1
fi

echo "----- importação -----"
cat "$LOG_DIR/import.log"
echo "----- execução -----"
cat "$LOG_DIR/run.log"

if grep -qE "SCRIPT ERROR|^ERROR:|Parse Error" "$LOG_DIR/import.log" "$LOG_DIR/run.log"; then
  echo "❌ Foram encontrados erros (veja acima)."
  exit 1
fi
echo "✅ Projeto OK."
