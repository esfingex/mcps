#!/usr/bin/env bash
# Actualiza un servicio: pull de imagen nueva + recreación del contenedor.
# La configuración persiste (volumen fuera del contenedor).
# Uso: ./scripts/update.sh searxng
set -euo pipefail

SERVICE="${1:-}"
[[ "$SERVICE" == "searxng" ]] || { echo "uso: $0 searxng"; exit 1; }

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF_DIR="${HOME}/.config/searxng"
PORT=8888
CONTAINER=searxng
IMAGE="docker.io/searxng/searxng:latest"

echo "==> pull de imagen nueva"
podman pull "${IMAGE}" >/dev/null

echo "==> recreando contenedor (la config se conserva en ${CONF_DIR})"
podman rm -f "${CONTAINER}" >/dev/null 2>&1 || true
podman run -d --name "${CONTAINER}" \
    -p "${PORT}:8080" \
    -v "${CONF_DIR}:/etc/searxng:Z" \
    "${IMAGE}" >/dev/null

sleep 5
curl -s --max-time 30 "http://localhost:${PORT}/search?q=test&format=json" | grep -q '"results"' \
    && echo "✓ actualizado y verificado" \
    || { echo "✗ falló la verificación — podman logs ${CONTAINER}"; exit 1; }
