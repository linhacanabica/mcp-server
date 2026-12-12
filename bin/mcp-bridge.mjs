#!/usr/bin/env node
// Linha Canabica MCP bridge: stdio (newline-delimited JSON-RPC) <-> Streamable HTTP.
// Zero dependencies, Node.js >= 18. Forwards to https://linhacanabica.com/mcp by default.
import { createInterface } from "node:readline";

const ENDPOINT = process.env.LINHA_CANABICA_MCP_URL || "https://linhacanabica.com/mcp";
let sessionId = null;
let protocolVersion = null;

const out = (obj) => process.stdout.write(JSON.stringify(obj) + "\n");
const err = (msg) => process.stderr.write("[linha-canabica-mcp] " + msg + "\n");

function rpcError(id, code, message) {
  return { jsonrpc: "2.0", id: id ?? null, error: { code, message } };
}

// Extract JSON-RPC messages from either an application/json or text/event-stream body.
function parseBody(contentType, text) {
  if (!text.trim()) return [];
  if (contentType.includes("text/event-stream")) {
    const msgs = [];
    for (const block of text.split(/\r?\n\r?\n/)) {
      const data = block.split(/\r?\n/).filter((l) => l.startsWith("data:")).map((l) => l.slice(5).trimStart()).join("\n");
      if (data) msgs.push(JSON.parse(data));
    }
    return msgs;
  }
  const parsed = JSON.parse(text);
  return Array.isArray(parsed) ? parsed : [parsed];
}

async function forward(line) {
  let msg;
  try { msg = JSON.parse(line); } catch { out(rpcError(null, -32700, "Parse error")); return; }
  const id = Array.isArray(msg) ? null : msg.id;
  const headers = { "Content-Type": "application/json", Accept: "application/json, text/event-stream" };
  if (sessionId) headers["Mcp-Session-Id"] = sessionId;
  if (protocolVersion) headers["Mcp-Protocol-Version"] = protocolVersion;
  try {
    const res = await fetch(ENDPOINT, { method: "POST", headers, body: line });
    const sid = res.headers.get("mcp-session-id");
    if (sid) sessionId = sid;
    const text = await res.text();
    if (res.status === 202 || (res.ok && !text.trim())) return; // notification accepted
    if (!res.ok && !text.trim().startsWith("{")) {
      if (id !== undefined && id !== null) out(rpcError(id, -32000, "HTTP " + res.status + " from MCP endpoint"));
      else err("HTTP " + res.status);
      return;
    }
    const msgs = parseBody(res.headers.get("content-type") || "", text);
    for (const m of msgs) {
      if (m?.result?.protocolVersion && !protocolVersion) protocolVersion = m.result.protocolVersion;
      out(m);
    }
  } catch (e) {
    if (id !== undefined && id !== null) out(rpcError(id, -32000, "Bridge error: " + e.message));
    else err(e.message);
  }
}

let chain = Promise.resolve();
const rl = createInterface({ input: process.stdin, crlfDelay: Infinity });
rl.on("line", (line) => {
  if (!line.trim()) return;
  chain = chain.then(() => forward(line));
});
rl.on("close", () => { chain.then(() => process.exit(0)); });
