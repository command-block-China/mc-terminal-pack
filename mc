#!/bin/sh
# Installed launcher. Keep this file executable.
MC_PACK_HOME="${MC_PACK_HOME:-$HOME/.mc-terminal-pack}"
exec python3 "$MC_PACK_HOME/mcapp.py" "$@"
