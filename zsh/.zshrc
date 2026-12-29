typeset -U path
path=($HOME/dotfiles/scripts $HOME/.local/bin $HOME/.opencode/bin $path)
export LC_ALL=en_US.UTF-8

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY EXTENDED_HISTORY
setopt HIST_IGNORE_ALL_DUPS HIST_FIND_NO_DUPS HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

# Completion (cache compdump for 24h)
autoload -Uz compinit
zmodload zsh/complist
_zcache="${XDG_CACHE_HOME:-$HOME/.cache}"
[[ -d $_zcache ]] || mkdir -p "$_zcache"
_zcomp="$_zcache/zcompdump"
_zstale=($_zcomp(N.mh+24))
if [[ ! -f $_zcomp ]] || (( ${#_zstale} )); then
    compinit -d "$_zcomp"
else
    compinit -C -d "$_zcomp"
fi
unset _zcache _zcomp _zstale
(( $+commands[dircolors] )) && eval "$(dircolors -b)"
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# Prefix history search on Up/Down arrows
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# fzf (Ctrl-R history, Ctrl-T files, Alt-C cd, **<Tab> completion)
if (( $+commands[fzf] )); then
    export FZF_DEFAULT_OPTS=" \
        --height=40% --layout=reverse --border=rounded --margin=0,1 \
        --color=bg+:#313244,bg:#181825,spinner:#b4befe,hl:#f38ba8 \
        --color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#b4befe \
        --color=marker:#b4befe,fg+:#cdd6f4,prompt:#b4befe,hl+:#f38ba8 \
        --color=border:#45475a"
    source <(fzf --zsh)
fi

typeset -g LAST_PROMPT_DIR=""

prompt_precmd() {
    if [[ $PWD != $LAST_PROMPT_DIR ]]; then
        LAST_PROMPT_DIR=$PWD
        PROMPT=$'%F{8}%1{%} %F{111}%B%/%b%f\n%F{red} %1{%} %f'
    else
        PROMPT='%F{red} %1{%} %f'
    fi
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd prompt_precmd

command_not_found_handler() {
    if (( $+commands[cowsay] )); then
        print -r -- "Command '$1' not found!" | cowsay -f actually >&2
    else
        print -ru2 -- "zsh: command not found: $1"
    fi
    return 127
}
