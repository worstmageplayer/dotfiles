#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

link() {
    local src="$DOTFILES/$1"
    local dst="$2"

    if [[ ! -e "$src" ]]; then
        printf 'missing %s\n' "$src" >&2
        return 1
    fi

    mkdir -p "$(dirname -- "$dst")"

    local src_real dst_real
    src_real="$(readlink -f -- "$src")"
    dst_real="$(readlink -f -- "$dst" 2>/dev/null || true)"

    if [[ -L "$dst" && -n "$dst_real" && "$dst_real" == "$src_real" ]]; then
        printf 'ok      %s\n' "$dst"
        return
    fi

    if [[ -e "$dst" && ! -L "$dst" ]]; then
        local bak="${dst}.bak.$(date +%Y%m%d%H%M%S)"
        local n=1
        while [[ -e "$bak" ]]; do
            bak="${dst}.bak.$(date +%Y%m%d%H%M%S).$n"
            n=$((n + 1))
        done
        mv -- "$dst" "$bak"
        printf 'backup  %s -> %s\n' "$dst" "$bak"
    fi

    ln -sfn -- "$src" "$dst"
    printf 'linked  %s -> %s\n' "$dst" "$src"
}

link hypr                 "$CONFIG_HOME/hypr"
link quickshell           "$CONFIG_HOME/quickshell"
link kitty                "$CONFIG_HOME/kitty"
link nvim                 "$CONFIG_HOME/nvim"
link fastfetch            "$CONFIG_HOME/fastfetch"
link pipewire/10-eq.conf  "$CONFIG_HOME/pipewire/pipewire.conf.d/10-eq.conf"
link zsh/.zshrc           "$HOME/.zshrc"
