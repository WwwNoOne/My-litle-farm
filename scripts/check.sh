#!/usr/bin/env bash
# 4 puertas de validación antes de abrir o conectar Roblox Studio:
#   1) rojo build      (compila y ensambla el árbol)
#   2) lune run tests  (pruebas unitarias headless de src/shared/Core/)
#   3) selene          (lint Luau)
#   4) stylua          (formato Luau; usa --fix para auto-formatear)
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

export PATH="$HOME/.rokit/bin:$PATH"

FIX_MODE=0
SKIP_LINT=0
for arg in "$@"; do
	case "$arg" in
		--fix) FIX_MODE=1 ;;
		--skip-lint) SKIP_LINT=1 ;;
		*)
			echo "Uso: ./scripts/check.sh [--fix] [--skip-lint]"
			exit 1
			;;
	esac
done

missing=()
for tool in rojo lune selene stylua; do
	if ! command -v "$tool" >/dev/null 2>&1; then
		missing+=("$tool")
	fi
done

if [ ${#missing[@]} -gt 0 ]; then
	echo "[ERROR] Faltan herramientas del toolchain: ${missing[*]}"
	echo "Ejecuta primero: ./scripts/install-tools.sh"
	exit 1
fi

mkdir -p build Packages

echo "==> [1/4] rojo build"
rojo build -o build/MyLittleFarm.rbxl

echo "==> [2/4] lune run tests/run"
lune run tests/run

if [ "$SKIP_LINT" -eq 0 ]; then
	echo "==> [3/4] selene src"
	selene src

	if [ "$FIX_MODE" -eq 1 ]; then
		echo "==> [4/4] stylua src tests (--fix)"
		stylua src tests
	else
		echo "==> [4/4] stylua --check src tests"
		stylua --check src tests
	fi
else
	echo "==> [3-4/4] Lint y formato omitidos (--skip-lint)"
fi

echo ""
echo "[OK] Todas las puertas pasaron en verde."
