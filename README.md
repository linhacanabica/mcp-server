# Linha Canabica MCP Server

[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
![Transport: Remote Streamable HTTP](https://img.shields.io/badge/transport-Remote%20Streamable%20HTTP-blue)
![Auth: none required](https://img.shields.io/badge/auth-No%20Auth%20Required-brightgreen)
![Read-only](https://img.shields.io/badge/access-read--only-lightgrey)
![Version: 2.1.0](https://img.shields.io/badge/version-2.1.0-informational)

**Official public MCP (Model Context Protocol) server for Linha Canabica: search, browse, verify and read the public medical-cannabis content of linhacanabica.com (articles, local Brazilian guides, treatment conditions, products, strains, brands and pages) from any AI agent.**

🇧🇷 [Ir para a versão em português](#-português-pt-br)

## Live endpoint

```
https://linhacanabica.com/mcp
```

- Transport: **Streamable HTTP** (JSON-RPC 2.0, `POST` only; `OPTIONS` for CORS preflight)
- Auth: **none required**
- Access: **read-only**, public content only (no form submission, sign-up or purchase tools)
- Language of the content: Portuguese (pt-BR)
- Protocol version (server card / `initialize`): `2025-06-18`
- Supported protocol versions: `2025-11-25`, `2025-06-18`, `2025-03-26`, `2024-11-05`
- Server info (live): `linhacanabica-conteudo` v`2.1.0`

### Discovery & Trust Center

| Resource | URL |
|---|---|
| MCP endpoint | https://linhacanabica.com/mcp |
| Server card | https://linhacanabica.com/.well-known/mcp/server-card.json |
| AI catalog | https://linhacanabica.com/.well-known/ai-catalog.json |
| llms.txt | https://linhacanabica.com/llms.txt |
| Sitemap | https://linhacanabica.com/sitemap.xml |
| Trust Center | https://linhacanabica.com/seguranca/ |
| Privacy (technical MCP logs) | https://linhacanabica.com/politica-de-privacidade/#logs-tecnicos-mcp |

### Catalog totals (live `get_site_info` / `list_sections`)

**2,016 indexed pages across 9 sections** (1,836 general pages via `list_pages` + 180 Brazilian local guides via `list_brazil_guides`), plus **48 verified laws** (23 state/DF + 25 municipal).

| Section slug | Name | Pages | `browse_tool` | Path prefix |
|---|---|---:|---|---|
| `blog` | Cannablog | 197 | `list_pages` | `/blog/` |
| `guias-locais` | Guias «Canabidiol em [Local]» | 180 | `list_brazil_guides` | `/blog/canabidiol-em-` |
| `tratamentos` | Tratamentos e condições | 211 | `list_pages` | `/servicos/` |
| `produtos` | Produtos | 577 | `list_pages` | `/empresa/` |
| `marcas` | Marcas e associações | 57 | `list_pages` | `/empresa/` |
| `strains` | Strains | 565 | `list_pages` | `/cannabis-strains/` |
| `guias` | Guias | 2 | `list_pages` | — |
| `paginas` | Páginas institucionais e gerais | 74 | `list_pages` | — |
| `web-stories` | Web Stories | 153 | `list_pages` | — |

Figures change as the site grows; re-check with `get_site_info` and `list_sections`.

### Hardening / fair-use limits

Verified against the live endpoint:

| Limit | Behavior |
|---|---|
| Methods | `POST` (JSON-RPC 2.0) and `OPTIONS` (CORS) only — `GET` returns **405** with `Allow: POST, OPTIONS` |
| Body size | Max **64 KB** (`65536` bytes) → **413** |
| Batch size | Max **8** calls per request → **400** / `-32600` |
| Rate limit | **30 POST** requests per **10 seconds** per IP → **429** |

## Tools

Seven **read-only** tools with **zero overlap**, verified against the live `tools/list` and server card. All are annotated `readOnlyHint: true`, `destructiveHint: false`, `idempotentHint: true`, `openWorldHint: false`. Unknown properties are rejected (`additionalProperties: false`).

| # | Tool | Description | Parameters |
|---|---|---|---|
| 1 | `get_site_info` | Site metadata, aggregate content & Brazilian regulation counts, discovery endpoints, and MCP fair-use limits. Does not list sections or pages. | _(none)_ |
| 2 | `list_sections` | All 9 content sections with exact page counts, path prefixes, sample URLs, and which browsing tool handles each section. | _(none)_ |
| 3 | `list_pages` | Enumerates pages across the **8 non-regional** sections. Rejects `guias-locais` / prefixes under `/blog/canabidiol-em*` — use `list_brazil_guides`. | `section` (enum, optional): `blog`, `tratamentos`, `produtos`, `marcas`, `strains`, `guias`, `paginas`, `web-stories`.<br>`path_prefix` (string, max 200, optional).<br>`limit` (integer, 1–50, default 20).<br>`offset` (integer, ≥0, default 0). |
| 4 | `list_brazil_guides` | Exclusively lists/filters the **180** verified Brazilian state, capital and municipal medicinal cannabis guides (`/blog/canabidiol-em-*`) and their verified laws (48: 23 state/DF + 25 municipal). | `uf` (string, 2 letters, optional).<br>`region` (enum, optional): `Norte`, `Nordeste`, `Centro-Oeste`, `Sudeste`, `Sul`.<br>`city` (string, max 80, optional).<br>`has_law` (boolean, optional).<br>`limit` (integer, 1–50, default 20).<br>`offset` (integer, ≥0, default 0). |
| 5 | `search_content` | Full-text keyword search across all **2,016** indexed public pages with relevance scoring, optional section filter, and pagination. | `query` (string, max 200, **required**).<br>`section` (enum, optional): all 9 slugs including `guias-locais`.<br>`limit` (integer, 1–25, default 10).<br>`offset` (integer, ≥0, default 0). |
| 6 | `check_url` | Lightweight existence and URL-resolution check (no full body download): validity, accessibility, index status, canonical URL, HTTP status, section, title. | `url` (string, max 500, **required**): full `https://linhacanabica.com/...` URL or site-relative path starting with `/`. |
| 7 | `get_page` | Fetches and converts the full readable Markdown of a single public page. Form pages and non-HTML files are not accessible; output truncated at 60,000 characters. | `url` (string, max 500, **required**): full URL or path starting with `/`. |

List/search responses include pagination fields (`total`, `offset`, `limit`, `returned`, `has_more`, `next_offset`). For the next page, repeat the call with `offset=next_offset`.

## Quickstart (curl)

```bash
curl -sS -X POST https://linhacanabica.com/mcp \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

Site info example:

```bash
curl -sS -X POST https://linhacanabica.com/mcp \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  -d '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"get_site_info","arguments":{}}}'
```

A full test script covering `initialize`, `tools/list` and all 7 tools is in [`examples/curl-test.sh`](examples/curl-test.sh).

## Connect your AI client

The endpoint is a remote server, so no install is needed for clients that support remote MCP. Config files live in [`examples/`](examples/). Client config formats change over time; check your client's MCP documentation if something differs.

### ChatGPT
In ChatGPT, enable Developer mode and add a custom MCP connector (Settings → Connectors). Use the URL `https://linhacanabica.com/mcp` and choose **No authentication**. Availability depends on your plan. Step by step (pt-BR): [Como comprar maconha online pelo ChatGPT e MCP](https://linhacanabica.com/blog/como-comprar-maconha-online-pelo-chatgpt-mcp/).

### Claude (web and Desktop)
- **Web / Desktop (custom connector):** Settings → Connectors → *Add custom connector*, URL `https://linhacanabica.com/mcp`. Availability depends on your plan.
- **Desktop via local stdio (`claude_desktop_config.json`):** use [`examples/claude-desktop.json`](examples/claude-desktop.json), which runs the bridge in this repo (needs Node.js ≥ 18).

### Cursor
Add to `~/.cursor/mcp.json` (or `.cursor/mcp.json` in a project): [`examples/cursor.json`](examples/cursor.json)

```json
{ "mcpServers": { "linha-canabica": { "url": "https://linhacanabica.com/mcp" } } }
```

### VS Code + GitHub Copilot
Add to `.vscode/mcp.json`: [`examples/vscode.json`](examples/vscode.json)

```json
{ "servers": { "linha-canabica": { "type": "http", "url": "https://linhacanabica.com/mcp" } } }
```

### Windsurf
Add to `~/.codeium/windsurf/mcp_config.json`: [`examples/windsurf.json`](examples/windsurf.json)

```json
{ "mcpServers": { "linha-canabica": { "serverUrl": "https://linhacanabica.com/mcp" } } }
```

### Gemini CLI
Add to `~/.gemini/settings.json`: [`examples/gemini-cli.json`](examples/gemini-cli.json)

```json
{ "mcpServers": { "linha-canabica": { "httpUrl": "https://linhacanabica.com/mcp" } } }
```

### stdio bridge (for stdio-only clients)
A zero-dependency Node.js (≥ 18) bridge that reads newline-delimited JSON-RPC from stdin, forwards it to the endpoint and writes responses to stdout:

```bash
npx -y github:linhacanabica/mcp-server        # or: node bin/mcp-bridge.mjs
echo '{"jsonrpc":"2.0","id":1,"method":"tools/list"}' | node bin/mcp-bridge.mjs
```

Set `LINHA_CANABICA_MCP_URL` to override the endpoint. The package name is `@linhacanabica/mcp-server`; it is not published to npm yet, so use the GitHub install above.

> Transparency: the endpoint and the bridge were tested with `curl` and Node. The per-client config snippets follow each client's documented format but were not exercised in every client.

## Related resources

- Landing page: <https://linhacanabica.com/mcp-cannabis-seu-corre-com-ia/>
- Trust Center: <https://linhacanabica.com/seguranca/>
- Privacy (technical MCP logs): <https://linhacanabica.com/politica-de-privacidade/#logs-tecnicos-mcp>
- Step-by-step guide: <https://linhacanabica.com/blog/como-comprar-maconha-online-pelo-chatgpt-mcp/>
- Medical cannabis catalog: <https://linhacanabica.com/produtos-com-cannabis-maconha-medicinal/>
- Open NLP research dataset: <https://github.com/linhacanabica/cannabis-research-nlp-dataset>

## Regulatory & medical disclaimer (Anvisa / Brazil)

This MCP server exposes **public, informational catalog and editorial data only**. It does **not** provide medical advice, does **not** prescribe, and does **not** intermediate sales. Access to cannabis-based products in Brazil requires a valid medical prescription and report (*receita médica e laudo*) under Brazilian regulations (Anvisa RDC 327/2019 and RDC 660/2022, and partner associations). Content does not replace guidance from a physician.

## Contributing & security

Issues and pull requests for the bridge and examples are welcome. Report vulnerabilities privately; see [SECURITY.md](SECURITY.md) (includes fair-use limits and Trust Center links). Licensed under the [MIT License](LICENSE).

---

## 🇧🇷 Português (pt-BR)

**Servidor MCP (Model Context Protocol) público e oficial da Linha Canabica v2.1.0: pesquise, navegue, verifique e leia o conteúdo público de cannabis medicinal do linhacanabica.com (artigos, guias regionais brasileiros, condições de tratamento, produtos, strains, marcas e páginas) a partir de qualquer agente de IA.**

- **Endpoint:** `https://linhacanabica.com/mcp` (Streamable HTTP, JSON-RPC 2.0, apenas `POST`/`OPTIONS`, sem autenticação, somente leitura).
- **Protocolo:** `2025-06-18` (suporta também `2025-11-25`, `2025-03-26`, `2024-11-05`). Servidor: `linhacanabica-conteudo` v`2.1.0`.
- **7 ferramentas somente leitura** (sem sobreposição; anotações `readOnlyHint: true`, `destructiveHint: false`, `idempotentHint: true`, `openWorldHint: false`):
  1. `get_site_info` — metadados, totais e endpoints de descoberta
  2. `list_sections` — as 9 seções e qual ferramenta navega cada uma
  3. `list_pages` — 1.836 páginas das 8 seções não regionais (`section`, `path_prefix`, `limit`, `offset`); rejeita `guias-locais` / `/blog/canabidiol-em*`
  4. `list_brazil_guides` — 180 guias regionais (`uf`, `region`, `city`, `has_law`, `limit`, `offset`); 48 leis verificadas (23 estaduais/DF + 25 municipais)
  5. `search_content` — busca paginada em 2.016 páginas (`query`, `section`, `limit`, `offset`)
  6. `check_url` — verificação leve de URL (`url`)
  7. `get_page` — leitura em Markdown (`url`)
- **Catálogo (ao vivo):** 2.016 páginas indexadas em 9 seções (1.836 gerais + 180 guias locais) e 48 leis verificadas. Veja a tabela de seções acima (`browse_tool`).
- **Limites:** corpo máx. 64 KB (413), lote máx. 8 (400/-32600), 30 POST / 10 s por IP (429); `GET` → 405 (`Allow: POST, OPTIONS`).
- **Descoberta:** [server card](https://linhacanabica.com/.well-known/mcp/server-card.json) · [Trust Center](https://linhacanabica.com/seguranca/) · [Privacidade (logs técnicos MCP)](https://linhacanabica.com/politica-de-privacidade/#logs-tecnicos-mcp)
- **Como conectar:** configs em [`examples/`](examples/) para Cursor, VS Code + Copilot, Windsurf, Gemini CLI e Claude Desktop; no ChatGPT e no Claude (web), conector personalizado com a URL do endpoint e sem autenticação. Guia: [Como comprar maconha online pelo ChatGPT e MCP](https://linhacanabica.com/blog/como-comprar-maconha-online-pelo-chatgpt-mcp/).
- **Catálogo de cannabis medicinal:** <https://linhacanabica.com/produtos-com-cannabis-maconha-medicinal/>

### Aviso regulatório e médico

Este servidor expõe apenas **dados públicos e informativos**. Ele **não** fornece orientação médica, **não** prescreve e **não** intermedia vendas. O acesso a produtos à base de cannabis no Brasil exige **receita médica e laudo** válidos, conforme a regulamentação brasileira (Anvisa RDC 327/2019, RDC 660/2022 e associações parceiras). O conteúdo não substitui a orientação de um médico.
