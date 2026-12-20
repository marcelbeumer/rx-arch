shopt -s globstar 

aws_vault_prompt() {
    if [[ -n "$AWS_VAULT" ]]; then
        echo "($AWS_VAULT) "
    fi
}

PS1='\w $(aws_vault_prompt)^ '

# prepend
export PATH=$HOME/.cargo/bin:$PATH
export PATH="$HOME/go/bin:$PATH"
export PATH="$HOME/.local/share/nvim/mason/bin:$PATH"
export PATH=$HOME/.local/bin:$PATH
export PATH="$HOME/bin:$PATH"
export PATH="./node_modules/.bin:$PATH"
export PATH="$HOME/.local/share/rx/bin:$PATH"
# append
export PATH=$PATH:/usr/local/go/bin

# Same socket as environment.d/ssh-agent.conf, for shells that did not get it
# from the systemd user manager (e.g. a compositor started from a TTY).
export SSH_AUTH_SOCK="${SSH_AUTH_SOCK:-$XDG_RUNTIME_DIR/ssh-agent.socket}"

if command -v mise &> /dev/null; then
  eval "$(mise activate bash)"
fi

export CDPATH=.:~/g/allow:~/g/deny:~/g/ask:~/dev
export EDITOR=nvim
export GONOPROXY=$CONF_GNOPROXY
export GONOSUMDB=$CONF_GONOSUMDB
export GOPRIVATE=$CONF_GOPRIVATE
export NVIM_GOPLS_LOCAL=$CONF_NVIM_GOPLS_LOCAL

alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias g='git'
alias n='nerdctl'
alias d='docker'
alias k='kubectl'
alias tf='terraform'
alias gdalb='git branch | grep -v "master" | xargs git branch -D'
alias ports='sudo lsof -P -i TCP -s TCP:LISTEN'

rp() { ( cd "$1" >/dev/null 2>&1 && pwd ); }
# open like macOS
open() { setsid xdg-open "$@" & }

# `source_env .env`
source_env() {
  # export $(echo $(cat $1 | sed 's/#.*//g'| xargs) | envsubst)
  export $(echo $(cat $1 | sed 's/#.*//g'| xargs) | envsubst)
  set -a # automatically export all variables
  source $1
  set +a
}

FNM_PATH="$HOME/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  eval "`fnm env`"
fi

if [ -f ~/.bash_aws ]; then
  . ~/.bash_aws
fi

if [ -f ~/.bash_k8s ]; then
  . ~/.bash_k8s
fi

if [ -f ~/.bash_local ]; then
  . ~/.bash_local
fi

if [ -f /home/linuxbrew/.linuxbrew/bin/brew ]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv bash)"
fi
