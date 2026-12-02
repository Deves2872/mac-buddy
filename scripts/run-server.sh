#!/bin/bash
# Starts the mac-buddy MCP server for Claude Code / the Claude desktop app.
# Needs uv (https://docs.astral.sh/uv/). Apps launched from the Dock don't always have the
# shell's PATH, so look in the usual install locations too.
ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
UV="$(command -v uv)"
for c in "$HOME/.local/bin/uv" "/opt/homebrew/bin/uv" "/usr/local/bin/uv" "$HOME/.cargo/bin/uv"; do
  [ -z "$UV" ] && [ -x "$c" ] && UV="$c"
done
if [ -z "$UV" ]; then
  echo "mac-buddy: uv is not installed. Install it with: curl -LsSf https://astral.sh/uv/install.sh | sh" >&2
  exit 1
fi
# Keep the Python environment outside the plugin folder, which is replaced on every update.
if [ -n "$CLAUDE_PLUGIN_DATA" ]; then
  export UV_PROJECT_ENVIRONMENT="$CLAUDE_PLUGIN_DATA/venv"
fi
exec "$UV" run --quiet --frozen --directory "$ROOT" mac-buddy-server
