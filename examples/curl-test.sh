#!/usr/bin/env bash
# Quick check of the public Linha Canabica MCP endpoint (no auth needed).
set -euo pipefail
URL="${1:-https://linhacanabica.com/mcp}"
H=(-H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream')

echo "== initialize"
curl -sS -X POST "$URL" "${H[@]}" -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"curl","version":"1.0"}}}'
echo; echo "== tools/list"
curl -sS -X POST "$URL" "${H[@]}" -d '{"jsonrpc":"2.0","id":2,"method":"tools/list"}'
echo; echo "== tools/call search_content"
curl -sS -X POST "$URL" "${H[@]}" -d '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"search_content","arguments":{"query":"óleo cbd ansiedade","limit":2}}}'
echo
