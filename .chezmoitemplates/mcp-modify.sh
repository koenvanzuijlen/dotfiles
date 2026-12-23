#!/bin/sh
# Only manage the MCP servers listed in .chezmoidata/ai.yaml. The app owns the
# rest of this file. jq keeps the key order. -j omits the trailing newline, the
# same as Claude.
{{- $set := dict }}
{{- $remove := list }}
{{- range $name, $server := .ai.mcpServers }}
{{-   if and $.isWorkMachine (hasKey $server "personalOnly") $server.personalOnly }}
{{-     $remove = append $remove $name }}
{{-   else if hasKey $server "urlFrom" }}
{{-     if not (hasKey $ $server.urlFrom) }}
{{-       fail (printf "%s is not set in .chezmoidata.toml" $server.urlFrom) }}
{{-     end }}
{{-     $_ := set $set $name (dict "url" (index $ $server.urlFrom)) }}
{{-   else }}
{{-     $_ := set $set $name $server }}
{{-   end }}
{{- end }}
exec jq -n -j --indent 2 \
  --arg client {{ .client | squote }} \
  --argjson set {{ $set | toJson | squote }} \
  --argjson remove {{ $remove | toJson | squote }} '
  def server:
    if $client == "desktop" then
      if .url then {command: "npx", args: ["-y", "mcp-remote", .url]}
      else {command, args: (.args // [])} end
    else
      (if .url then {type: "http", url} else {type: "stdio", command, args: (.args // [])} end)
      + (if $client == "copilot" then {tools: ["*"]} else {} end)
    end;
  ([inputs][0] // {})
  | if .mcpServers or ($set | length) > 0 then
      .mcpServers |= (reduce $remove[] as $name (. // {}; del(.[$name])) + ($set | map_values(server)))
    else . end'
