#!/usr/bin/env bash
# Instala a Godot (Linux) e os modelos de exportação Web.
# Uso: bash tools/install_godot.sh
# Variáveis opcionais: GODOT_VERSION (padrão 4.7.2), GODOT_HOME (padrão ~/.local/godot)
set -euo pipefail

GODOT_VERSION="${GODOT_VERSION:-4.7.2}"
GODOT_HOME="${GODOT_HOME:-$HOME/.local/godot}"
TEMPLATES_DIR="$HOME/.local/share/godot/export_templates/${GODOT_VERSION}.stable"
BASE_URL="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable"

mkdir -p "$GODOT_HOME" "$TEMPLATES_DIR"

if [ ! -x "$GODOT_HOME/godot" ]; then
  echo "Baixando a Godot ${GODOT_VERSION}..."
  tmp="$(mktemp -d)"
  curl -fsSL --retry 3 -o "$tmp/godot.zip" "$BASE_URL/Godot_v${GODOT_VERSION}-stable_linux.x86_64.zip"
  unzip -q "$tmp/godot.zip" -d "$tmp"
  mv "$tmp/Godot_v${GODOT_VERSION}-stable_linux.x86_64" "$GODOT_HOME/godot"
  chmod +x "$GODOT_HOME/godot"
  rm -rf "$tmp"
fi

if [ ! -f "$TEMPLATES_DIR/web_nothreads_release.zip" ]; then
  echo "Baixando os modelos de exportação (Web)..."
  tmp="$(mktemp -d)"
  curl -fsSL --retry 3 -o "$tmp/templates.tpz" "$BASE_URL/Godot_v${GODOT_VERSION}-stable_export_templates.tpz"
  unzip -q -j "$tmp/templates.tpz" 'templates/web_*' 'templates/version.txt' -d "$TEMPLATES_DIR"
  rm -rf "$tmp"
fi

"$GODOT_HOME/godot" --headless --version
ls "$TEMPLATES_DIR"
echo "Godot pronta: $GODOT_HOME/godot"
