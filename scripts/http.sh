#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/public"
PORT="${1:-8888}"
IP="$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") {print $(i+1); exit}}')"
IP="${IP:-127.0.0.1}"

echo "http://${IP}:${PORT}/"
exec python3 -m http.server "$PORT"
