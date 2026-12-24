#!/usr/bin/env bash
# Instala Rokit, las herramientas de rokit.toml (Rojo, Wally, Lune, Selene, StyLua)
# y los paquetes Luau de wally.toml.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

export PATH="$HOME/.rokit/bin:$PATH"

if ! command -v rokit >/dev/null 2>&1; then
	echo "[1/3] Instalando Rokit en ~/.rokit/bin ..."
	curl -sSf https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.sh | bash
	export PATH="$HOME/.rokit/bin:$PATH"
else
	echo "[1/3] Rokit ya está instalado: $(rokit --version)"
fi

echo "[2/3] Instalando toolchain fijado en rokit.toml ..."
rokit install

echo "[3/3] Instalando paquetes Luau de wally.toml ..."
wally install

echo ""
echo "Listo. Ejecuta './scripts/check.sh' para validar todas las puertas."
