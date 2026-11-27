# MCP servers — catálogo curado (2026) y guías

Alternativa a las tools nativas: si tu cliente de IA solo habla **MCP**
(Model Context Protocol), estos servidores le agregan capacidades. Tu
giskard-assistant ya tiene cliente MCP integrado (pestaña MCP del sidebar).

## Lo que NO reinstalar si usás giskard-assistant

Filesystem, Git, Memory, Fetch y la búsqueda web ya están cubiertos por las
tools nativas de la extensión + SearXNG de este repo + giskard-sys (memoria
BCF + grafo). Instalarlos por MCP sería duplicado.

## Catálogo curado (noviembre 2026)

| MCP | Para qué | Instalación | ¿Key? |
|---|---|---|---|
| **Playwright** (Microsoft, oficial) | Browser real: E2E y scraping con render (SPAs, formularios) | `npx @playwright/mcp@latest` | No |
| **Context7** | Docs versionadas de librerías al vuelo (anti-alucinación de APIs) | remote `https://mcp.context7.com/mcp` | No |
| **SQLite** | Consultar DBs locales en lenguaje natural | `uvx mcp-server-sqlite --db-path X` | No |
| **Postgres MCP Pro** | Postgres con modo read-only, planes y health checks | `pipx install postgres-mcp` | No |
| **GitHub** (oficial, OAuth) | PRs/issues/repos sin token en configs | remote `https://api.githubcopilot.com/mcp/` | OAuth |
| **Sequential Thinking** | Razonamiento estructurado paso a paso | `npx @modelcontextprotocol/server-sequential-thinking` | No |
| **DeepWiki** | Explicación de repos públicos | remote `https://mcp.deepwiki.com/mcp` | No |
| **Firecrawl / Exa** | Scraping agéntico / búsqueda semántica | remote (OAuth) | Free tier |

## Advertencias vigentes

1. **Puppeteer MCP está archivado** → usá Playwright siempre.
2. Los reference servers de GitHub/Postgres/SQLite fueron archivados → usar
   las versiones vendor o comunidad mantenidas.
3. **Máximo 3-7 servers por cliente**: cada uno agrega tools al contexto y
   agranda la superficie de prompt injection.
4. **Read-only primero**; write solo tras auditar el server.

## Guía: mcp-searxng contra tu instancia local (probado end-to-end)

Con el SearXNG de este repo corriendo (`localhost:8888`), en
**giskard-assistant → pestaña MCP → Add Server**:

| Campo | Valor |
|---|---|
| Nombre | `searxng-local` |
| Tipo | `stdio` |
| Command/URL | `env SEARXNG_URL=http://localhost:8888 npx -y mcp-searxng` |

> El truco `env VAR=x comando` es necesario porque el spawn del cliente MCP
> corre con `shell:false` y sin env propio (protección anti-inyección) —
> `/usr/bin/env` hace de wrapper legítimo para pasarle la URL de TU instancia.

1. Activá el server y habilitá las tools: `searxng_web_search`,
   `searxng_search_suggestions`, `searxng_instance_info`, `web_url_read`.
2. Probá pidiéndole al modelo: "busca bioequivalentes farmacias chile" —
   el call MCP va a tu SearXNG y vuelve con resultados JSON.

**Verificación end-to-end (2026-11-27)**: handshake MCP + tools/list +
tools/call contra la instancia local — resultados reales de
cruzverde.cl/degrees con motores duckduckgo+google.

## Por qué NO usar un MCP público de búsqueda por defecto

Los MCP públicos de búsqueda usan APIs con keys y cuotas (Brave/Tavily) o
instancias SearXNG ajenas que bloquean el uso programático. Con TU instancia
(en este repo) el trazo es local, gratis y auditable.

## Stack inicial sugerido

- **Proyecto de datos local (ej. comparador de precios)**: SQLite + Playwright
  + Context7 (catálogo + scraping + docs) con SearXNG detrás.
- **Desarrollo web**: Playwright + Context7 + GitHub.
- **Investigación**: SearXNG/MCP de búsqueda + DeepWiki + Memory.
