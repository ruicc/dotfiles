fzf_files_editor() {
  local selection
  selection=$(
    if git rev-parse --show-toplevel >/dev/null 2>&1; then
      git ls-files -z --cached --others --exclude-standard -- . ':(exclude,glob)**/node_modules/**'
    else
      fd --type f --type l --hidden --exclude .git --exclude node_modules --print0
    fi | fzf --multi --read0 --print0 --query="$*" \
      --preview 'bat --color=always --paging=never --line-range=:300 -- {}'
  ) || return
  selection=${selection%$'\0'}
  [[ -n "$selection" ]] && "$EDITOR" -- "${(@0)selection}" </dev/tty
}

fzf_select_repository() {
  local repo_path
  repo_path=$(ghq list -p | fzf --select-1 --query="$*") || return
  [[ -n "$repo_path" ]] && cd -- "$repo_path"
}

alias vif=fzf_files_editor
alias repo=fzf_select_repository
