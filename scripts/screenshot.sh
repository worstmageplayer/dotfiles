#!/usr/bin/env bash
set -euo pipefail

pgrep -x slurp >/dev/null 2>&1 && exit 0

umask 077
dir="${XDG_RUNTIME_DIR:-/tmp}/screenshots"
mkdir -m 700 -p -- "$dir"

title="$(
    hyprctl activewindow -j 2>/dev/null |
    jq -r 'if (.title // "") == "" then "screenshot" else .title end' 2>/dev/null |
    tr -d '\000-\037\177' |
    sed 's#[/\\:*?"<>|]#_#g' |
    cut -c1-80 || true
)"
title="${title:-screenshot}"
timestamp="$(date +'%Y-%m-%d_%H-%M-%S')"
output="${dir}/${timestamp}-${title}.png"

hyprpicker -r -z &
picker=$!
trap 'kill "$picker" 2>/dev/null || true' EXIT
sleep 0.1

region="$(slurp -b 00000080 -c ffffffff -w 1)"
grim -g "$region" "$output"
wl-copy --type image/png < "$output"
