# MCPs — servicios de IA gestionados con Podman

Colección personal de **servicios e infraestructura MCP** para asistentes de
IA (giskard-assistant, OpenCode, etc.), instalados y gestionados con **Podman**
en tu propio hardware. Sin API keys de pago, sin nubes de terceros.

## Qué hay acá

| Servicio | Qué hace | Puerto | Estado |
|---|---|---|---|
| [SearXNG](./searxng/) | Meta-buscador (Google+Bing+DDG agregados) con salida JSON para tools `web_search` | 8888 | ✅ activo |

Cada servicio vive en su carpeta con su configuración y se instala con un
script idempotente (`scripts/`). Nada queda hardcodeado: los secretos se
generan en tu máquina al instalar y nunca se suben al repo.

## Instalación rápida (SearXNG)

```bash
git clone git@github.com:esfingex/mcps.git && cd mcps
./scripts/install.sh searxng
```

El script: genera `searxng/settings.yml` con un secret aleatorio (si no
existe), hace `podman pull`, levanta el contenedor en `:8888` y verifica que
la API JSON responda.

## Probar

```bash
curl -s "http://localhost:8888/search?q=paracetamol&format=json" | head -c 400
```

Si devuelve `{"query": ... "results": [...]}` — listo.

## Gestión diaria

```bash
podman start searxng      # arrancar (tras reboot)
podman stop searxng       # parar
podman logs searxng       # ver logs
./scripts/update.sh searxng   # pull + recrear el contenedor
./scripts/uninstall.sh searxng  # quitar contenedor (conserva config)
```

Auto-arranque al boot (systemd user, opcional): ver [quadlet/](./quadlet/).

## Conectarlo a tu asistente de IA

- **giskard-assistant (VS Code)**: sus tools nativas `web_search`/`web_fetch`
  (wave 112) usan este SearXNG — setting
  `giskard-assistant.webSearch.searxngUrl` (default `http://localhost:8888`).
- **Vía MCP**: si tu cliente solo entiende MCP, montá `mcp-searxng` apuntando
  a tu instancia — guía en [mcp/](./mcp/).

## Por qué SearXNG local

Los buscadores (Google, Bing, DDG, Mojeek, Ecosia) bloquean el scraping
directo con anti-bot (probado 2026-11-27: 202/403 desde scripting). Un
SearXNG propio consulta a esos motores como navegador y te entrega JSON
limpio, en tu máquina, sin registrar nada.

## Requisitos

- Podman 4+ (probado con 6.2.1, rootless)
- 2 GB de RAM libres
- Nada más.

## Licencia

GPL-3.0 — igual que el resto del ecosistema giskard.
