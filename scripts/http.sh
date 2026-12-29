#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/public"
if [[ ! -d "$DIR" ]]; then
    printf 'Directory not found: %s\n' "$DIR" >&2
    exit 1
fi

PORT="${1:-8888}"
if [[ ! "$PORT" =~ ^[0-9]+$ ]] || (( PORT < 1 || PORT > 65535 )); then
    printf 'Invalid port: %s\n' "$PORT" >&2
    exit 1
fi

IP="$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") {print $(i+1); exit}}' || true)"
BIND="${2:-}"
if [[ -z "$IP" ]]; then
    IP="127.0.0.1"
    BIND="${BIND:-127.0.0.1}"
else
    BIND="${BIND:-0.0.0.0}"
fi

cd -- "$DIR"
printf 'http://%s:%s/\n' "$IP" "$PORT"
exec python3 -m http.server "$PORT" --bind "$BIND"
