[[ $- != *i* ]] && return

export PATH="$HOME/.local/bin:$HOME/.local/bin/maint:$PATH"

alias ls='ls --color=auto'
alias grep='grep --color=auto'

__archbook_git() {
    local dir="$PWD" head
    while [[ -n "$dir" ]]; do
        if [[ -f "$dir/.git/HEAD" ]]; then
            read -r head < "$dir/.git/HEAD"
            if [[ "$head" == ref:\ refs/heads/* ]]; then
                printf ' \001\e[38;2;212;216;222m\002%s\001\e[0m\002' "${head#ref: refs/heads/}"
            else
                printf ' \001\e[38;2;212;216;222m\002%s\001\e[0m\002' "${head:0:7}"
            fi
            return
        fi
        dir="${dir%/*}"
    done
}

PS1='\[\e[38;2;255;255;255m\]\W\[\e[0m\]$(__archbook_git) \[\e[38;2;212;216;222m\]❯\[\e[0m\] '
alias fastfetch='fetch'
