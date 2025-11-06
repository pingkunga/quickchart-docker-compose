#!/usr/bin/env sh
set -euo pipefail

# install envsubst if missing (Alpine)
apk add --no-cache gettext > /dev/null 2>&1 || true

mkdir -p /etc/nginx/conf.d

rm -f /etc/nginx/conf.d/quickchart.conf

for f in /etc/nginx/conf.d.template/*; do
  [ -f "$f" ] || continue
  envsubst '\$API_KEY \$DOMAIN' < "$f" > /etc/nginx/conf.d/00-$(basename "$f" .template)
done

exec nginx -g 'daemon off;'