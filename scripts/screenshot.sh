#!/usr/bin/env bash
set -euo pipefail

mkdir -p /tmp/screenshots

title="$(
    hyprctl activewindow -j |
    jq -r '.title // "screenshot"' |
    sed 's#[/\\:*?"<>|]#_#g'
)"
timestamp="$(date +'%Y-%m-%d_%H-%M-%S')"
output="/tmp/screenshots/${timestamp}-${title}.png"

hyprpicker -r -z &
picker=$!
trap 'kill "$picker" 2>/dev/null || true' EXIT
sleep 0.1

region="$(slurp -b 00000080 -c ffffffff -w 1)"
grim -g "$region" "$output"
wl-copy < "$output"
