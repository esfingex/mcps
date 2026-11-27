#!/usr/bin/env bash
# Instala/actualiza SearXNG en Podman (rootless), idempotente.
# Uso: ./scripts/install.sh searxng
set -euo pipefail

SERVICE="${1:-}"
[[ "$SERVICE" == "searxng" ]] || { echo "uso: $0 searxng"; exit 1; }

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF_DIR="${HOME}/.config/searxng"
PORT=8888
CONTAINER=searxng
IMAGE="docker.io/searxng/searxng:latest"

echo "==> 1/5 Configuración"
mkdir -p "${CONF_DIR}"
if [[ -f "${CONF_DIR}/settings.yml" ]]; then
    echo "    ya existe ${CONF_DIR}/settings.yml — se conserva"
else
    SECRET="$(head -c 24 /dev/urandom | base64 | tr -d '/+=')"
    sed "s/CAMBIAME-SE-GENERA-EN-INSTALL/${SECRET}/" \
        "${BASE_DIR}/searxng/settings.yml.example" > "${CONF_DIR}/settings.yml"
    echo "    creado con secret aleatorio nuevo"
fi

echo "==> 2/5 Imagen"
podman pull "${IMAGE}" >/dev/null
echo "    ${IMAGE} ok"

echo "==> 3/5 Contenedor"
if podman ps -a --format '{{.Names}}' | grep -qx "${CONTAINER}"; then
    podman rm -f "${CONTAINER}" >/dev/null
    echo "    contenedor previo eliminado (recreación)"
fi
podman run -d --name "${CONTAINER}" \
    -p "${PORT}:8080" \
    -v "${CONF_DIR}:/etc/searxng:Z" \
    "${IMAGE}" >/dev/null
echo "    contenedor ${CONTAINER} arriba en :${PORT}"

echo "==> 4/5 Esperando arranque"
sleep 5
podman ps --format '{{.Names}} {{.Status}}' | grep "${CONTAINER}"

echo "==> 5/5 Verificación de la API JSON"
Q="test"
RESP=$(curl -s --max-time 30 "http://localhost:${PORT}/search?q=${Q}&format=json" || true)
if echo "${RESP}" | grep -q '"results"'; then
    N=$(echo "${RESP}" | grep -o '"url"' | wc -l)
    echo "    ✓ API JSON responde (${N} resultados para '${Q}')"
    echo
    echo "INSTALADO. Prueba:  curl 'http://localhost:${PORT}/search?q=paracetamol&format=json'"
    echo "Arranque tras reboot: podman start ${CONTAINER}  (o instalá el quadlet: ver quadlet/)"
else
    echo "    ✗ La API no respondió — revisá: podman logs ${CONTAINER}"
    exit 1
fi
