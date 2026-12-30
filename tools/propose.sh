#!/bin/sh
# Checks that the last commit can be proposed to the marketplace, then prints the
# lines to add to its plugins.yaml.
set -eu
tools=$(cd "$(dirname "$0")" && pwd)
cd "$(git rev-parse --show-toplevel)"

refuse() {
  echo "not ready: $1" >&2
  exit 1
}

# shellcheck source=tools/plugin-fields.sh
. "$tools/plugin-fields.sh"

name=$(field name)
version=$(field version)
[ "$name" != hello ] || refuse "choose a name other than hello"
[ "$(field author)" != "Your name" ] || refuse "put your name in author, in plugin/plugin.yaml"
[ "$(field summary)" != "Adds a greeting to every response." ] || refuse "write the summary, in plugin/plugin.yaml"
[ -n "$(field description)" ] || refuse "write the description, in plugin/plugin.yaml"
! grep -q "It is an example, to" plugin/plugin.yaml || refuse "write the description, in plugin/plugin.yaml"
[ -f plugin/logo.svg ] || refuse "draw plugin/logo.svg"
[ "$(git hash-object plugin/logo.svg)" != ce4be1aafbb99b396f8dea748080894da81f7008 ] || refuse "draw your own plugin/logo.svg"
in_handler name "$name" || refuse "the name is not the same in plugin/handler.lua and plugin/plugin.yaml"
in_handler version "$version" || refuse "the version is not the same in plugin/handler.lua and plugin/plugin.yaml"
[ -f LICENSE ] || refuse "add a LICENSE file"
[ -z "$(git status --porcelain)" ] || refuse "commit your changes"
[ -n "$(git branch --remotes --contains HEAD)" ] || refuse "push your last commit"

repository=$(git remote get-url origin | sed -E 's#^(git@github\.com:|ssh://git@github\.com/)#https://github.com/#; s#\.git$##')
case "$repository" in
  https://github.com/*) ;;
  *) refuse "the repository must be on GitHub" ;;
esac

license="TO FILL IN: the SPDX identifier of your license"
if grep -q "Apache License" LICENSE; then license=Apache-2.0; fi

cat << ENTRY
  - name: $name
    repository: $repository
    path: plugin
    license: $license
    versions:
      - version: $version
        commit: "$(git rev-parse HEAD)"
ENTRY
