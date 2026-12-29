fzf_files_editor() {
  local selection
  if [[ -d .git ]]; then
    selection=$(git ls-files --cached --others --exclude-standard |
      grep -v node_modules | fzf --multi --preview 'cat -- {}' --query="$*") || return
  else
    selection=$(find . -type f | grep -v node_modules |
      fzf --multi --preview 'cat -- {}' --query="$*") || return
  fi
  [[ -n "$selection" ]] && "$EDITOR" -- "${(@f)selection}" </dev/tty
}

fzf_select_repository() {
  local repo_path
  repo_path=$(ghq list -p | fzf --select-1 --query="$*") || return
  [[ -n "$repo_path" ]] && cd -- "$repo_path"
}

alias vif=fzf_files_editor
alias repo=fzf_select_repository
if (( $+commands[rg] )); then
  export FZF_DEFAULT_COMMAND='rg --files --hidden'
elif (( $+commands[ag] )); then
  export FZF_DEFAULT_COMMAND='ag -g ""'
fi
