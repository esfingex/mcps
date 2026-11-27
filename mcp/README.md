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

## Guía: mcp-searxng contra tu instancia local

Con el SearXNG de este repo corriendo (`localhost:8888`):

1. En tu cliente MCP (giskard-assistant → pestaña MCP → Add Server):
   - **Comando**: `npx -y mcp-searxng`
   - **Env**: `SEARXNG_URL=http://localhost:8888`
2. Activá el server y habilitá la tool `search`.
3. Probá pidiéndole al modelo: "busca paracetamol chile" — el call MCP va a
   tu SearXNG y vuelve con resultados JSON.

## Por qué NO usar un MCP público de búsqueda por defecto

Los MCP públicos de búsqueda usan APIs con keys y cuotas (Brave/Tavily) o
instancias SearXNG ajenas que bloquean el uso programático. Con TU instancia
(en este repo) el trazo es local, gratis y auditable.

## Stack inicial sugerido

- **Proyecto de datos local (ej. comparador de precios)**: SQLite + Playwright
  + Context7 (catálogo + scraping + docs) con SearXNG detrás.
- **Desarrollo web**: Playwright + Context7 + GitHub.
- **Investigación**: SearXNG/MCP de búsqueda + DeepWiki + Memory.
