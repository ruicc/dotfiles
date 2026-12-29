# Reuse the forwarded socket in tmux and screen.
agent="$HOME/tmp/ssh-agent-$USER"
if [[ -S "$SSH_AUTH_SOCK" && "$SSH_AUTH_SOCK" == /tmp/*/agent.<-> ]]; then
  mkdir -p "$HOME/tmp" && ln -snf "$SSH_AUTH_SOCK" "$agent" && export SSH_AUTH_SOCK="$agent"
elif [[ ! -S "$SSH_AUTH_SOCK" && -S "$agent" ]]; then
  export SSH_AUTH_SOCK="$agent"
fi
unset agent
