#!/bin/bash
set -euo pipefail
username=$(id -un)
login_home=$HOME
system=$(nix build "$@" --no-link --no-write-lock-file --print-out-paths '.#darwinConfigurations.macbook-pro.system')
home=$(nix build "$@" --no-link --no-write-lock-file --print-out-paths '.#home')
files="$home/home-files"
bin="$system/etc/profiles/per-user/$username/bin"
test -z "$(find -H "$files" -type l ! -exec test -e {} \; -print)"
for command in git ghq vim tmux watch direnv fzf mtr zsh; do test -x "$bin/$command"; done
"$system/sw/bin/nix" --version
"$bin/vim" -Nu NONE -i NONE -n -es -X -c 'if !has("patch-9.2.1608") | cquit 1 | endif' -c 'qa!'

# Exercise the generated files without touching the real home or agent.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Test the built daemon policy and the optional per-user include together.
(
  mkdir "$tmp/nix"
  export NIX_USER_CONF_FILES="$tmp/nix/nix.conf"
  unset NIX_CONFIG
  ln -s "$files/.config/nix/nix.conf" "$NIX_USER_CONF_FILES"
  export NIX_CONF_DIR="$system/etc/nix"
  test "$(nix config show trusted-users)" = root
  test "$(nix config show require-sigs)" = true
  test -z "$(nix config show trusted-substituters)"
  expected=$(printf '%s\n' https://cache.iog.io https://cache.nixos.org)
  check_caches() {
    actual=$(nix config show substituters | tr ' ' '\n' | sed 's:/$::' | LC_ALL=C sort)
    test "$actual" = "$expected"
  }
  check_caches
  nix config show trusted-public-keys | grep -Fq 'hydra.iohk.io:f/Ea+s+dFdN+3Y/G+FDgSq+a5NEWhJGzdjvKNGv0/EQ='
  echo 'substituters = https://ignored.invalid' > "$tmp/nix/caches.conf"
  check_caches
  echo 'connect-timeout = 222' > "$tmp/nix/secrets.conf"
  test "$(nix config show connect-timeout)" = 222
)
export HOME="$tmp"
export PATH="$bin:$system/sw/bin:/usr/bin:/bin:/usr/sbin:/sbin"
unset SSH_AUTH_SOCK GIT_CONFIG_GLOBAL XDG_CONFIG_HOME
git config --file "$HOME/.gitconfig" user.name 'Test User'
git config --file "$HOME/.gitconfig" user.email test@example.org
bash scripts/git-identity.sh
ln -sf "$files/.gitconfig" "$HOME/.gitconfig"
bash scripts/git-identity.sh
test "$(git config --global --includes user.email)" = test@example.org
test "$(git config --global --includes alias.sw)" = switch
test "$(git config --global --includes pull.ff)" = only
git init -q -b main "$tmp/aliases"
git -C "$tmp/aliases" -c commit.gpgsign=false commit -qm initial --allow-empty
git -C "$tmp/aliases" br | grep -Fq main
git -C "$tmp/aliases" tags >/dev/null

for tool in node rg fd bat nixd nixfmt typescript-language-server tsc prettier \
    pyright-langserver ruff bash-language-server shfmt vscode-json-language-server \
    yaml-language-server rust-analyzer rustfmt metals scalafmt fourmolu; do
  test -x "$bin/$tool" || { echo "Missing $tool" >&2; exit 1; }
done
(
  mkdir "$tmp/editor"
  cp scripts/check-vim.vim "$tmp/editor/check.vim"
  cd "$tmp/editor"
  ln -s "$files/.vim" .vim
  ln -s "$files/.vimrc" .vimrc
  echo '{"x":1}' >test.json
  env -i HOME="$PWD" USER="$username" PATH="$PATH" TERM=xterm-256color COLORTERM=truecolor SHELL=/bin/sh \
    vim -X -n -i NONE -es --cmd "set t_Co=256" -V1vim.log test.json -c 'autocmd VimEnter * ++nested source check.vim' 2>startup.log &&
    test -f passed || {
      cat startup.log vim.log >&2
      if test -e errors; then cat errors >&2; fi
      exit 1
    }
)
tmux -S "$tmp/socket" -f /dev/null new-session -d 'sleep 10'
tmux -S "$tmp/socket" source-file "$files/.tmux.conf"
test "$(tmux -S "$tmp/socket" show-options -gv prefix)" = C-s
tmux -S "$tmp/socket" list-keys -T root | grep -Eq "C-Left +resize-pane -L 6"
tmux -S "$tmp/socket" kill-server
for f in .zshenv .zprofile .zshrc; do
  zsh -n "$files/$f"
  LOGIN_HOME="$login_home" /usr/bin/perl -pe 's/\Q$ENV{LOGIN_HOME}\E/$ENV{HOME}/g' "$files/$f" > "$HOME/$f"
done
ln -s "$files/.config" "$HOME/.config"
git init -q -b 'prompt%F' "$tmp/prompt"
mkdir "$tmp/prompt/empty"
echo initial > "$tmp/prompt/tracked"
git -C "$tmp/prompt" add tracked
git -C "$tmp/prompt" -c commit.gpgsign=false commit -qm initial
# shellcheck disable=SC2016
env -i HOME="$HOME" PATH="$PATH" USER="$username" SHELL=/bin/zsh TERM=xterm-256color \
  zsh -dfic '
    source ~/.zshenv
    source ~/.zshrc
    cd "$HOME/prompt/empty" || exit 1
    if [[ -f ~/.config/starship.toml ]]; then
      # hm-session-vars embeds the login home even when HOME is isolated.
      export STARSHIP_CONFIG="$HOME/.config/starship.toml"
      (( $+functions[prompt_starship_precmd] && ! $+functions[steeef_precmd] )) || exit 1
      [[ $(starship prompt --terminal-width=120) == *git:prompt%%F* ]] || exit 1
    else
      (( $+functions[steeef_precmd] )) || exit 1
    fi
    [[ -o autocd && $aliases[gr] == "git grep" && $aliases[ll] == "ls -lh" && -f "$HOME/.cache/zsh/zcompdump-$ZSH_VERSION" ]] &&
      (( $+functions[_direnv_hook] && $+functions[fzf_files_editor] )) &&
      (( $+functions[_zsh_autosuggest_start] && $+functions[_zsh_highlight] )) &&
      [[ $(bindkey "^R") == *fzf-history-widget && $(bindkey "^T") == *fzf-file-widget &&
         $(bindkey "^[c") == *fzf-cd-widget ]] &&
      [[ $HISTSIZE == 100000 && $SAVEHIST == 50000 && -o sharehistory &&
         -o histignorespace && -o histfindnodups && -o histexpiredupsfirst && -o extendedhistory ]]
  '
# Home Manager skips Starship on dumb terminals. Exercise the fallback.
# shellcheck disable=SC2016
env -i HOME="$HOME" PATH="$PATH" USER="$username" SHELL=/bin/zsh TERM=dumb STARSHIP_SHELL=zsh \
  zsh -dfc '
    source ~/.zshenv
    source ~/.zshrc
    cd "$HOME/prompt/empty" || exit 1
    (( $+functions[steeef_precmd] && ! $+functions[prompt_starship_precmd] )) || exit 1
    steeef_precmd
    [[ $vcs_info_msg_0_ == *prompt%%F* && $vcs_info_msg_0_ != *●* ]] || exit 1
    echo changed >> ../tracked
    steeef_precmd
    [[ $vcs_info_msg_0_ == *"%F{$steeef_colors[host]}●"* ]] || exit 1
    git add ../tracked || exit 1
    touch ../new
    steeef_precmd
    [[ $vcs_info_msg_0_ == *"%F{$steeef_colors[dir]}●%F{$steeef_colors[new]}●"* ]] || exit 1
  '
test -r "$files/.config/direnv/lib/hm-nix-direnv.sh"
ln -s "$files/.direnvrc" "$HOME/.direnvrc"
(
  cd "$tmp"
  export XDG_CONFIG_HOME="$tmp/.config" XDG_DATA_HOME="$tmp/.local/share"
  export XDG_CACHE_HOME="$tmp/.cache" XDG_STATE_HOME="$tmp/.local/state"
  echo 'if type use_flake >/dev/null; then export DOT_NIX_TEST=ok; fi' > .envrc
  unset DOT_NIX_TEST
  direnv allow .
  test "$(direnv exec . printenv DOT_NIX_TEST)" = ok
)
echo "OK: Home Manager, Git, Vim, tmux, Zsh, Starship, direnv"
