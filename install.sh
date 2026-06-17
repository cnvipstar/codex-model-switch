#!/usr/bin/env bash
# Installer for codex-model-switch: symlinks codex-model.sh into a bin dir on your PATH.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/codex-model.sh"
chmod +x "$SRC"

BIN="${BIN_DIR:-$HOME/.local/bin}"
mkdir -p "$BIN"
ln -sf "$SRC" "$BIN/codex-model"
echo "✅ linked: $BIN/codex-model -> $SRC"

case ":$PATH:" in
  *":$BIN:"*) echo "✅ '$BIN' is on your PATH. Run:  codex-model" ;;
  *) echo "ℹ️  '$BIN' is not on your PATH. Add this to your shell rc (e.g. ~/.zshrc):"
     echo "      export PATH=\"$BIN:\$PATH\"" ;;
esac
