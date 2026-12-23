#!/bin/sh
# Copy the MCP servers from the rulesync source to Claude Desktop, because
# rulesync does not support this app. Claude Desktop owns the other settings.
# jq keeps the key order. -j omits the trailing newline, the same as Claude.
{{- $mcp := includeTemplate "dot_config/rulesync/dot_rulesync/private_mcp.jsonc.tmpl" . | fromJsonc }}
exec jq -n -j --indent 2 \
  --argjson servers {{ $mcp.mcpServers | toJson | squote }} '
  def server:
    if .url then {command: "npx", args: ["-y", "mcp-remote", .url]}
    else {command, args: (.args // [])} + (if .env then {env} else {} end) end;
  ([inputs][0] // {})
  | if .mcpServers or ($servers | length) > 0 then
      .mcpServers = ($servers | map_values(server))
    else . end'
