typeset -U path
path=($HOME/dotfiles/scripts $HOME/.local/bin $HOME/.opencode/bin $path)
export LC_ALL=en_US.UTF-8

typeset -g LAST_PROMPT_DIR=""

prompt_precmd() {
    if [[ $PWD != $LAST_PROMPT_DIR ]]; then
        LAST_PROMPT_DIR=$PWD
        PROMPT=$'%F{8}%1{%} %F{111}%B%/%b%f\n%F{red} %1{%} %f'
    else
        PROMPT='%F{red} %1{%} %f'
    fi
}
precmd_functions+=(prompt_precmd)

command_not_found_handler() {
    print "Command '$1' not found!" | cowsay -f actually
    return 127
}
