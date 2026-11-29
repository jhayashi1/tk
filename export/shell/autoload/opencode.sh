# Wrapper to run OpenCode with oh-my-opencode only when requested.
# Default behavior:
# - `opencode` => vanilla OpenCode (no oh-my-opencode)
# - `omo`      => OpenCode + oh-my-opencode (runtime-only override)
#
# Requirement:
# - `~/.config/opencode/opencode.json` should NOT already contain oh-my-opencode.

omo() {
  local config_file="$HOME/.config/opencode/opencode.json"
  local updated_json

  updated_json=$(jq '
    .plugin = (
      (.plugin // [])
      | if any(.[]; test("^oh-my-opencode(@.*)?$")) then
          .
        else
          . + ["oh-my-opencode@latest"]
        end
    )
  ' "$config_file")

  OPENCODE_CONFIG_CONTENT="$updated_json" opencode "$@"
}