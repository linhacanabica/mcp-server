# Security Policy

## Reporting a vulnerability

Please report security issues **privately** through any of these channels:

- GitHub ["Report a vulnerability"](https://github.com/linhacanabica/mcp-server/security/advisories/new) (Security tab of this repository)
- Email: [falecom@linhacanabica.com](mailto:falecom@linhacanabica.com)
- Contact form: [https://linhacanabica.com/contato/](https://linhacanabica.com/contato/)

Do not open public issues for vulnerabilities. We will acknowledge reports and coordinate disclosure with you.

## Scope

This repository (v**2.1.0**) contains only a public stdio bridge and example client configs for the
public endpoint `https://linhacanabica.com/mcp`. The live server (`linhacanabica-conteudo` v2.1.0)
exposes **7 read-only tools** with no form submission, account registration or purchase capabilities.
It requires **no authentication** and serves only public content from linhacanabica.com. There are no
secrets in this repository; if you find one, please report it as above.

## Trust Center & privacy

- Trust Center: [https://linhacanabica.com/seguranca/](https://linhacanabica.com/seguranca/)
- Privacy policy (technical MCP logs): [https://linhacanabica.com/politica-de-privacidade/#logs-tecnicos-mcp](https://linhacanabica.com/politica-de-privacidade/#logs-tecnicos-mcp)

**Linha Canabica has no formal security certifications** (SOC 2, ISO 27001 or similar) and **does not
operate a bug bounty program**. Reports are still welcome through the channels above.

## Fair use / rate limits

The endpoint is a free public service with these live limits (v2.1.0):

- Methods: `POST` (JSON-RPC 2.0) and `OPTIONS` (CORS) only — `GET` returns **405** (`Allow: POST, OPTIONS`)
- Max request body: **64 KB** → **413**
- Max batch size: **8** → **400** / `-32600`
- Rate limit: **30 POST** requests per **10 seconds** per IP → **429**

Please keep request volume reasonable, cache results on your side, and avoid loops or bulk scraping.
Traffic that looks abusive may be rate limited or blocked without notice.

## Regulatory note

Content is informational and does not replace medical advice. See the disclaimer in the [README](README.md).
