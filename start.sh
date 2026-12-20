#!/bin/sh
set -eu
# Required env: APP_UUID, FEED_TOKEN. Optional: PUBLIC_HOST (defaults to
# Render's RENDER_EXTERNAL_HOSTNAME). PORT is injected by Render (10000).
: "${APP_UUID:?APP_UUID env var required}"
: "${FEED_TOKEN:?FEED_TOKEN env var required}"
PORT="${PORT:-10000}"
HOST="${PUBLIC_HOST:-${RENDER_EXTERNAL_HOSTNAME:-localhost}}"
mkdir -p /tmp/lists /tmp/app/feed
for f in /etc/app/seeds/*.yaml; do
  b=$(basename "$f")
  [ -f "/tmp/lists/$b" ] || cp "$f" "/tmp/lists/$b"
done
sed "s/__APP_UUID__/$APP_UUID/g" /etc/app/core.yaml.tmpl > /tmp/app/core.yaml
sed -e "s/__PORT__/$PORT/g" -e "s/__FEED_TOKEN__/$FEED_TOKEN/g" \
  /etc/app/edge.conf.tmpl > /tmp/app/edge.conf
# subscription feed (base64 vless links, one per country)
: > /tmp/app/links.txt
while read -r cc; do
  [ -n "$cc" ] || continue
  lower=$(printf '%s' "$cc" | tr 'A-Z' 'a-z')
  printf 'vless://%s@%s:443?encryption=none&security=tls&sni=%s&fp=chrome&type=ws&host=%s&path=%%2Fch%%2F%s#%s-Home\n' \
    "$APP_UUID" "$HOST" "$HOST" "$HOST" "$lower" "$cc" >> /tmp/app/links.txt
done < /etc/app/seeds/countries.txt
base64 /tmp/app/links.txt | tr -d '\n' > /tmp/app/feed/list.txt
/usr/local/bin/core -d /tmp -f /tmp/app/core.yaml &
/usr/local/bin/refresh &
exec /usr/local/bin/edge run --config /tmp/app/edge.conf --adapter caddyfile
