#!/bin/sh
# Starts a gateway with the plugin and checks its answers. Docker is the only
# requirement.
set -eu
cd "$(dirname "$0")"

trap 'docker compose down --timeout 1 > /dev/null 2>&1' EXIT
docker compose up --build --detach --wait --quiet-pull || { docker compose logs gateway; exit 1; }

failed=0
expect() { # PATH HEADER VALUE
  value=$(docker compose exec -T gateway wget -qSO /dev/null "http://127.0.0.1:8000$1" 2>&1 | tr -d '\r' | sed -n "s/^ *$2: //p")
  if [ "$value" = "$3" ]; then
    echo "ok: $1 answers $2: $3"
  else
    echo "FAILED: $1 answers $2: '$value' instead of '$3'"
    failed=1
  fi
}

expect /default X-Hello "Hello, world"
expect /custom X-Greeting "Hello, Soaig"

exit $failed
