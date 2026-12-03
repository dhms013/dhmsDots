# shellcheck shell=bash

if ! pkg-present opencode-beta && pkg-present opencode-bin; then
  echo "Switch opencode-bin to opencode-beta"

  pkgdrop opencode-bin
  if pkg-present opencode-bin; then
    exit 1
  fi

  pkgadd opencode-beta || exit 1
fi

pkg-present opencode-beta || exit 0

remove_legacy_skills_plugin() {
  local config="$1" edits status updated
  [[ -f "$config" ]] || return 0
  config=$(realpath -- "$config") || return 1

  # Use jq to tokenize JSONC, then find the exact ranges to remove. Keeping
  # everything outside those ranges preserves comments and unrelated settings.
  edits=$(jq -crRs '
    def tokens:
      [match("\"(?:\\\\.|[^\"\\\\])*\"|//[^\r\n]*|/\\*[\\s\\S]*?\\*/|[{}\\[\\]:,]|[^\\s{}\\[\\]:,\"/]+|[^\\s]"; "g")
       | select(.string | (startswith("//") or startswith("/*")) | not)];
    def without_trailing_commas:
      . as $tokens
      | [range(length) as $i | $tokens[$i]
         | select(.string != "," or ($tokens[$i + 1].string | IN("]", "}") | not))];
    def package_name:
      if type == "array" then .[0]
      elif type == "object" then .package
      else . end;
    def remove_entry:
      (package_name | strings | test("^opencode-agent-skills(@.+)?$")) // false;
    def ranges($tokens):
      reduce range($tokens | length) as $i (
        {depth: 0, ranges: []};
        $tokens[$i].string as $token
        | if .depth == 1 and ($tokens[$i - 1].string | IN("{", ","))
            and ($token | startswith("\"")) then
            ($token | fromjson) as $key
            | .in_plugins = (($key | IN("plugin", "plugins")) and $tokens[$i + 2].string == "[")
            | .start = null | .previous_comma = null
          elif .depth == 2 and .in_plugins then
            if ($token | IN(",", "]")) and .start != null then
              if ($tokens[.start:$i] | without_trailing_commas | map(.string) | join(" ") | fromjson | remove_entry) then
                .ranges += [[$tokens[.start].offset, ($tokens[$i - 1] | .offset + .length)]]
                | if $token == "," then
                    .ranges += [[$tokens[$i].offset, $tokens[$i].offset + 1]]
                  elif .previous_comma != null then
                    .ranges += [[.previous_comma, .previous_comma + 1]]
                  else . end
              else .previous_comma = (if $token == "," then $tokens[$i].offset else null end) end
              | .start = null
            elif .start == null and $token != "]" then .start = $i
            else . end
          else . end
        | if ($token | IN("{", "[")) then .depth += 1
          elif ($token | IN("}", "]")) then .depth -= 1
          else . end
      ) | .ranges | unique | reverse;
    tokens as $tokens
    | ($tokens | without_trailing_commas | map(.string) | join(" ") | fromjson) as $config
    | if ($config | type) == "object" then ranges($tokens) else error("expected object") end
  ' "$config" 2>/dev/null) || {
    echo "Could not parse $config; OpenCode configuration left unchanged" >&2
    return 1
  }
  [[ "$edits" != '[]' ]] || return 0

  updated=$(mktemp -- "${config}.XXXXXX") || return 1
  jq -jRs --argjson edits "$edits" \
    'reduce $edits[] as [$start, $end] (. ; .[:$start] + .[$end:])' "$config" > "$updated" &&
    chmod --reference="$config" "$updated" &&
    mv -fT -- "$updated" "$config"
  status=$?
  if (( status != 0 )); then
    rm -f -- "$updated"
    return "$status"
  fi
  echo "Removed incompatible opencode-agent-skills from $config"
}

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
remove_legacy_skills_plugin "$config_dir/opencode.json" || exit 1
remove_legacy_skills_plugin "$config_dir/opencode.jsonc" || exit 1

if command -v herdr >/dev/null; then
  echo "Install the Herdr integration for OpenCode"
  herdr integration install opencode
fi
