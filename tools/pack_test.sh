#!/bin/sh
# Tests pack.sh on a copy of the plugin.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R "$root/plugin" "$work/plugin"
cd "$work"

expect() { # WHAT WANTED FOUND
  if [ "$2" != "$3" ]; then
    echo "FAILED: $1: '$3' instead of '$2'" >&2
    exit 1
  fi
  echo "ok: $1"
}

touch plugin/.DS_Store
mkdir plugin/lib
echo 'return {}' > plugin/lib/text.lua
expect "the archive has the name and the version" hello-0.1.0.tar.gz "$("$root/tools/pack.sh")"
expect "it holds one folder, with the name of the plugin" \
  "hello/ hello/handler.lua hello/lib/ hello/lib/text.lua hello/logo.svg hello/plugin.yaml hello/schema.json" \
  "$(tar -tzf hello-0.1.0.tar.gz | sort | paste -s -d ' ' -)"

sed 's/version: 0.1.0/version: 0.2.0/' plugin/plugin.yaml > changed
cp changed plugin/plugin.yaml
expect "two versions are refused" \
  "not packed: the version is not the same in plugin/handler.lua and plugin/plugin.yaml" "$("$root/tools/pack.sh" 2>&1 || true)"
rm plugin/schema.json
expect "a missing file is refused" "not packed: plugin/schema.json is missing" "$("$root/tools/pack.sh" 2>&1 || true)"
