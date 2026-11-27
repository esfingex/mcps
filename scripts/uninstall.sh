#!/usr/bin/env bash
# Quita el contenedor (la configuración en ~/.config/searxng SE CONSERVA).
# Uso: ./scripts/uninstall.sh searxng
set -euo pipefail

SERVICE="${1:-}"
[[ "$SERVICE" == "searxng" ]] || { echo "uso: $0 searxng"; exit 1; }

echo "==> quitando contenedor searxng"
podman rm -f searxng >/dev/null 2>&1 && echo "✓ contenedor eliminado" || echo "(no estaba)"
echo "config conservada en ~/.config/searxng (borrala a mano si querés empezar de cero)"
