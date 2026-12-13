#!/usr/bin/env bash
# Quick check of the public Linha Canabica MCP endpoint v2.1.0 (no auth needed).
# Tests initialize, tools/list, and all 7 read-only tools.
set -euo pipefail
URL="${1:-https://linhacanabica.com/mcp}"
H=(-H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream')

echo "== initialize"
curl -sS -X POST "$URL" "${H[@]}" -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"curl","version":"1.0"}}}'
echo; echo "== tools/list"
curl -sS -X POST "$URL" "${H[@]}" -d '{"jsonrpc":"2.0","id":2,"method":"tools/list"}'
echo; echo "== tools/call get_site_info"
curl -sS -X POST "$URL" "${H[@]}" -d '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"get_site_info","arguments":{}}}'
echo; echo "== tools/call list_sections"
curl -sS -X POST "$URL" "${H[@]}" -d '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"list_sections","arguments":{}}}'
echo; echo "== tools/call list_pages"
curl -sS -X POST "$URL" "${H[@]}" -d '{"jsonrpc":"2.0","id":5,"method":"tools/call","params":{"name":"list_pages","arguments":{"section":"blog","limit":2}}}'
echo; echo "== tools/call list_brazil_guides"
curl -sS -X POST "$URL" "${H[@]}" -d '{"jsonrpc":"2.0","id":6,"method":"tools/call","params":{"name":"list_brazil_guides","arguments":{"uf":"SP","limit":2}}}'
echo; echo "== tools/call search_content"
curl -sS -X POST "$URL" "${H[@]}" -d '{"jsonrpc":"2.0","id":7,"method":"tools/call","params":{"name":"search_content","arguments":{"query":"óleo cbd ansiedade","limit":2}}}'
echo; echo "== tools/call check_url"
curl -sS -X POST "$URL" "${H[@]}" -d '{"jsonrpc":"2.0","id":8,"method":"tools/call","params":{"name":"check_url","arguments":{"url":"/blog/canabidiol-em-marica/"}}}'
echo; echo "== tools/call get_page"
curl -sS -X POST "$URL" "${H[@]}" -d '{"jsonrpc":"2.0","id":9,"method":"tools/call","params":{"name":"get_page","arguments":{"url":"/blog/sistema-endocanabinoide/"}}}'
echo
