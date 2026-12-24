#!/usr/bin/env bash
# Script de arranque de sesión para My Little Farm.
# Verifica MCP de Roblox Studio, toolchain Luau, corre las 4 puertas y lanza rojo serve.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

export PATH="$HOME/.rokit/bin:$HOME/.local/bin:$PATH"

echo "=============================================="
echo "  My Little Farm — Arranque de Sesión Dev"
echo "=============================================="
echo ""

echo "[1/3] Estado del gateway MCP de Roblox Studio:"
if command -v roblox-mcp >/dev/null 2>&1; then
	roblox-mcp status || true
else
	echo "  (roblox-mcp no encontrado en PATH; verifica ~/.local/bin/roblox-mcp)"
fi
echo ""

echo "[2/3] Validando código y pruebas antes de sincronizar:"
if command -v rojo >/dev/null 2>&1 && command -v lune >/dev/null 2>&1; then
	if [ ! -d "Packages/Knit" ] && [ ! -f "Packages/Knit.lua" ] && command -v wally >/dev/null 2>&1; then
		echo "  Instalando paquetes de Wally..."
		wally install
	fi
	./scripts/check.sh
else
	echo "  [AVISO] Toolchain Luau incompleto. Ejecuta: ./scripts/install-tools.sh"
	exit 1
fi
echo ""

echo "[3/3] Iniciando rojo serve (puerto 34872)..."
echo "  -> En Roblox Studio abre el plugin Rojo y haz clic en Connect (UNA sola conexión)."
echo "  -> Verifica en Output: [MyLittleFarm][Server] Boot y [MyLittleFarm][Client] Boot."
echo ""
exec rojo serve default.project.json
