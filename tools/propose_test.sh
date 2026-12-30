#!/bin/sh
# Tests propose.sh on a copy of the plugin, in a repository of its own.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

git init --quiet "$work/plugin"
cd "$work/plugin"
git config user.name test
git config user.email test@example.com
git config commit.gpgsign false
git remote add origin git@github.com:someone/soaig-plugin-stamp.git
mkdir plugin
cat > plugin/plugin.yaml << 'YAML'
name: hello
version: 1.2.0
author: Your name
summary: Adds a greeting to every response.
YAML
cp "$root/plugin/logo.svg" plugin/logo.svg
echo 'local _M = { name = "stamp", version = "1.2.0" }' > plugin/handler.lua

expect() { # TEXT
  output=$("$root/tools/propose.sh" 2>&1) || true
  case "$output" in
    *"$1"*) echo "ok: $1" ;;
    *) echo "FAILED: '$output' instead of '$1'" >&2; exit 1 ;;
  esac
}

change() { # FROM TO FILE
  sed "s/$1/$2/" "$3" > "$work/changed"
  cp "$work/changed" "$3"
}

expect "not ready: choose a name"
change "name: hello" "name: stamp" plugin/plugin.yaml
expect "not ready: put your name"
change "Your name" "Someone" plugin/plugin.yaml
expect "not ready: write the summary"
change "Adds a greeting to every response" "Stamps each request" plugin/plugin.yaml
expect "not ready: write the description"
sed -n '/^description:/,/^#/p' "$root/plugin/plugin.yaml" >> plugin/plugin.yaml
expect "not ready: write the description"
change "It is an example, to" "Give the text in its settings, to" plugin/plugin.yaml
expect "not ready: draw your own plugin/logo.svg"
rm plugin/logo.svg
expect "not ready: draw plugin/logo.svg"
echo '<svg xmlns="http://www.w3.org/2000/svg"/>' > plugin/logo.svg
change stamp other plugin/handler.lua
expect "not ready: the name is not the same"
change other stamp plugin/handler.lua
change 1.2.0 1.1.0 plugin/handler.lua
expect "not ready: the version is not the same"
change 1.1.0 1.2.0 plugin/handler.lua
expect "not ready: add a LICENSE"
echo "Another license" > LICENSE
expect "not ready: commit your changes"
git add .
git commit --quiet --message "feat: stamp"
expect "not ready: push your last commit"
git update-ref refs/remotes/origin/main HEAD
expect "license: TO FILL IN"
cp "$root/LICENSE" LICENSE
git add .
git commit --quiet --message "docs: license"
git update-ref refs/remotes/origin/main HEAD
expect "  - name: stamp
    repository: https://github.com/someone/soaig-plugin-stamp
    path: plugin
    license: Apache-2.0
    versions:
      - version: 1.2.0
        commit: \"$(git rev-parse HEAD)\""
git remote set-url origin https://example.com/stamp
expect "not ready: the repository must be on GitHub"
