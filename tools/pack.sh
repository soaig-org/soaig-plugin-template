#!/bin/sh
# Makes the archive that an administrator sends from the portal: one folder, with the
# name of the plugin. It needs no key, because nobody signs it. Usage: tools/pack.sh
set -eu
tools=$(cd "$(dirname "$0")" && pwd)
# shellcheck source=tools/plugin-fields.sh
. "$tools/plugin-fields.sh"

refuse() {
  echo "not packed: $1" >&2
  exit 1
}

for file in plugin.yaml schema.json handler.lua; do
  [ -f "plugin/$file" ] || refuse "plugin/$file is missing"
done
name=$(field name)
version=$(field version)
in_handler name "$name" || refuse "the name is not the same in plugin/handler.lua and plugin/plugin.yaml"
in_handler version "$version" || refuse "the version is not the same in plugin/handler.lua and plugin/plugin.yaml"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R plugin "$work/$name"
# What an editor or a system leaves there, such as .DS_Store.
find "$work/$name" -name '.*' -prune -exec rm -rf {} +
# macOS would add its own files to the archive.
COPYFILE_DISABLE=1 tar -czf "$name-$version.tar.gz" -C "$work" "$name"
echo "$name-$version.tar.gz"
