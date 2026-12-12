# Linha Canabica MCP Server

[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
![Transport: Remote Streamable HTTP](https://img.shields.io/badge/transport-Remote%20Streamable%20HTTP-blue)
![Auth: none required](https://img.shields.io/badge/auth-No%20Auth%20Required-brightgreen)
![Read-only](https://img.shields.io/badge/access-read--only-lightgrey)

**Official public MCP (Model Context Protocol) server for Linha Canabica: search and read the public medical-cannabis content of linhacanabica.com (articles, treatment conditions, products, strains, brands, guides) from any AI agent.**

🇧🇷 [Ir para a versão em português](#-português-pt-br)

## Live endpoint

```
https://linhacanabica.com/mcp
```

- Transport: **Streamable HTTP** (JSON-RPC 2.0, `POST`)
- Auth: **none required**
- Access: **read-only**, public content only (no form submission, sign-up or purchase tools)
- Language of the content: Portuguese (pt-BR)
- Protocol version returned by `initialize`: `2025-03-26`
- Server info (live): `linhacanabica-conteudo` v`1.0.0`

According to the [landing page](https://linhacanabica.com/mcp-cannabis-seu-corre-com-ia/) (checked 2026-12-12), the indexed content includes 1,833 pages: 577 products, 565 strains, 57 brands, 211 treatment and condition pages, 196 Cannablog articles and 153 Web Stories. Figures change as the site grows.

## Tools

Verified against the live `tools/list` response. All tools are annotated `readOnlyHint: true`, `destructiveHint: false`, `idempotentHint: true`, `openWorldHint: false`.

| Tool | Description (as returned by the server, pt-BR) | Parameters |
|---|---|---|
| `search_content` | Busca páginas públicas de linhacanabica.com (artigos do Cannablog, condições de tratamento, produtos, strains, marcas e guias) por palavras-chave em português. Retorna título, URL, seção e resumo. Somente leitura. | `query` (string, **required**): keywords or question, preferably in Portuguese.<br>`limit` (integer, 1–20, default 8): number of results.<br>`section` (enum, optional): `Blog`, `Tratamento`, `Produto`, `Strain`, `Marca`, `Guia`, `Página`, `Web Story`. |
| `get_page` | Lê uma página pública de linhacanabica.com e devolve o conteúdo principal em Markdown (título, descrição, URL canônica e texto). Aceita URL completa ou caminho (ex.: /blog/). Páginas de formulário não são acessíveis. Somente leitura. | `url` (string, **required**): full linhacanabica.com URL or a path starting with `/`. |

Both tools reject unknown properties (`additionalProperties: false`).

## Quickstart (curl)

```bash
curl -sS -X POST https://linhacanabica.com/mcp \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

Search example:

```bash
curl -sS -X POST https://linhacanabica.com/mcp \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  -d '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"search_content","arguments":{"query":"óleo cbd ansiedade","limit":2}}}'
```

Real response (trimmed): the `result` contains a Markdown `content` block ("# Search results for: …", numbered results with title, URL and section) and a `structuredContent` object with `query`, `total` and `results[]` (`title`, `url`, `section`, `description`, `score`). A full test script is in [`examples/curl-test.sh`](examples/curl-test.sh).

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
- Step-by-step guide: <https://linhacanabica.com/blog/como-comprar-maconha-online-pelo-chatgpt-mcp/>
- Medical cannabis catalog: <https://linhacanabica.com/produtos-com-cannabis-maconha-medicinal/>
- Open NLP research dataset: <https://github.com/linhacanabica/cannabis-research-nlp-dataset>

## Regulatory & medical disclaimer (Anvisa / Brazil)

This MCP server exposes **public, informational catalog and editorial data only**. It does **not** provide medical advice, does **not** prescribe, and does **not** intermediate sales. Access to cannabis-based products in Brazil requires a valid medical prescription and report (*receita médica e laudo*) under Brazilian regulations (Anvisa RDC 327/2019 and RDC 660/2022, and partner associations). Content does not replace guidance from a physician.

## Contributing & security

Issues and pull requests for the bridge and examples are welcome. Report vulnerabilities privately; see [SECURITY.md](SECURITY.md) (includes a fair-use note). Licensed under the [MIT License](LICENSE).

---

## 🇧🇷 Português (pt-BR)

**Servidor MCP (Model Context Protocol) público e oficial da Linha Canabica: pesquise e leia o conteúdo público de cannabis medicinal do linhacanabica.com (artigos, condições de tratamento, produtos, strains, marcas e guias) a partir de qualquer agente de IA.**

- **Endpoint:** `https://linhacanabica.com/mcp` (Streamable HTTP, JSON-RPC 2.0, sem autenticação, somente leitura).
- **Ferramentas (verificadas ao vivo):** `search_content` (busca por palavras-chave, com `limit` e filtro `section`) e `get_page` (lê uma página em Markdown a partir de uma URL ou caminho). Veja a tabela acima.
- **Números do catálogo** (página de apresentação, conferidos em 12/12/2026): 1.833 páginas indexadas, 577 produtos, 565 strains, 57 marcas, 211 páginas de tratamento e condições, 196 artigos do Cannablog e 153 Web Stories.
- **Como conectar:** use as configs prontas em [`examples/`](examples/) para Cursor, VS Code + Copilot, Windsurf, Gemini CLI e Claude Desktop; no ChatGPT e no Claude (web), adicione um conector personalizado com a URL do endpoint e sem autenticação. Guia passo a passo: [Como comprar maconha online pelo ChatGPT e MCP](https://linhacanabica.com/blog/como-comprar-maconha-online-pelo-chatgpt-mcp/).
- **Catálogo de cannabis medicinal:** <https://linhacanabica.com/produtos-com-cannabis-maconha-medicinal/>

### Aviso regulatório e médico

Este servidor expõe apenas **dados públicos e informativos**. Ele **não** fornece orientação médica, **não** prescreve e **não** intermedia vendas. O acesso a produtos à base de cannabis no Brasil exige **receita médica e laudo** válidos, conforme a regulamentação brasileira (Anvisa RDC 327/2019, RDC 660/2022 e associações parceiras). O conteúdo não substitui a orientação de um médico.
