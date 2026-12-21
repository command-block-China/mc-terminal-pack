#!/bin/sh
set -eu

HOME_DIR=${HOME:-.}
INSTALL_DIR="$HOME_DIR/.mc-terminal-pack"
BIN_DIR="$HOME_DIR/bin"
PROFILE="$HOME_DIR/.profile"
MARKER_BEGIN="# >>> MC Terminal Pack >>>"
MARKER_END="# <<< MC Terminal Pack <<<"

rm -rf "$INSTALL_DIR"
rm -rf "$HOME_DIR/Documents/.mc-terminal-pack"   # 旧版路径
rm -f "$BIN_DIR/mc"

if [ -f "$PROFILE" ]; then
    # Remove only the block inserted by this installer.
    awk -v begin="$MARKER_BEGIN" -v end="$MARKER_END" '
        $0 == begin { skip=1; next }
        $0 == end { skip=0; next }
        !skip { print }
    ' "$PROFILE" > "$PROFILE.tmp"
    mv "$PROFILE.tmp" "$PROFILE"
fi

echo "MC Terminal Pack uninstalled."
echo "Your other files and profile settings were left untouched."
