# shellcheck shell=sh
# Reads the plugin of the current folder. Sourced by propose.sh and pack.sh.

field() { # KEY
  sed -n "s/^$1: *//p" plugin/plugin.yaml | tr -d "\"'"
}

in_handler() { # KEY VALUE
  grep -Eq "(^|[^a-z_])$1 = \"$2\"" plugin/handler.lua
}
