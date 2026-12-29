# prompt style and colors based on Steve Losh's Prose theme:
# http://github.com/sjl/oh-my-zsh/blob/master/themes/prose.zsh-theme
#
# vcs_info modifications from Bart Trojanowski's zsh prompt:
# http://www.jukie.net/bart/blog/pimping-out-zsh-prompt
#
# git untracked files modification from Brian Carper:
# http://briancarper.net/blog/570/git-info-in-your-zsh-prompt

export VIRTUAL_ENV_DISABLE_PROMPT=1

autoload -Uz add-zsh-hook vcs_info
setopt prompt_subst

# Preserve the steeef palette on both 256-color and basic terminals.
typeset -gA steeef_colors
if (( terminfo[colors] >= 256 )); then
  steeef_colors=(user 135 host 166 dir 118 branch 81 new 161)
else
  steeef_colors=(user magenta host yellow dir green branch cyan new red)
fi

zstyle ':vcs_info:*' enable git svn
zstyle ':vcs_info:*:steeef:*' check-for-changes true
zstyle ':vcs_info:*:steeef:*' unstagedstr "%F{$steeef_colors[host]}●"
zstyle ':vcs_info:*:steeef:*' stagedstr "%F{$steeef_colors[dir]}●"
zstyle ':vcs_info:*:steeef:*' formats "(%F{$steeef_colors[branch]}%b%u%c%m%f) "
zstyle ':vcs_info:*:steeef:*' actionformats "(%F{$steeef_colors[branch]}%b%u%c%m%f)(%F{$steeef_colors[dir]}%a%f) "
zstyle ':vcs_info:*+set-message:steeef:*' hooks steeef-status

function +vi-steeef-status() {
  # Branch names may contain literal Zsh prompt escapes.
  hook_com[branch]=${hook_com[branch]//\%/%%}
  hook_com[misc]=''
  [[ $vcs == git ]] || return 0
  local entry
  if git ls-files --others --directory --no-empty-directory --exclude-standard -- :/ 2>/dev/null | read -r entry; then
    hook_com[misc]="%F{$steeef_colors[new]}●"
  fi
}

steeef_precmd() {
  vcs_info steeef
  steeef_venv=''
  if [[ -n $VIRTUAL_ENV ]]; then
    steeef_venv="(%F{blue}${${VIRTUAL_ENV:t}//\%/%%}%f) "
  fi
  steeef_level=$SHLVL
  [[ -z $TMUX ]] || steeef_level=$(( SHLVL - 1 ))
}
add-zsh-hook precmd steeef_precmd

PROMPT='
%F{$steeef_colors[user]}%n%f at %F{$steeef_colors[host]}%m%f in %F{$steeef_colors[dir]}%~%f ${vcs_info_msg_0_}${steeef_venv}: ${steeef_level}
$ '
