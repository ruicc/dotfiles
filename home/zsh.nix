{ config, lib, pkgs, ... }:
{
  home.sessionVariables = {
    EDITOR = "vim";
    LANG = "ja_JP.UTF-8";
  } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    ANDROID_HOME = "${config.home.homeDirectory}/Library/Android/sdk";
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultCommand = "fd --type f --type l --hidden --exclude .git --exclude node_modules";
    fileWidget.command = config.programs.fzf.defaultCommand;
    changeDirWidget.command = "fd --type d --hidden --exclude .git --exclude node_modules";
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      # Keep the two-line layout without requiring a Nerd Font.
      format = "$directory$git_branch$git_commit$git_state$git_status$nix_shell$haskell$rust$python$nodejs$cmd_duration$line_break$character";
      directory.truncate_to_repo = false;
      directory.read_only = " ro";
      git_branch.symbol = "git:";
      git_commit.tag_symbol = "tag:";
      nix_shell.symbol = "nix ";
      haskell.symbol = "hs ";
      rust.symbol = "rs ";
      python.symbol = "py ";
      nodejs.symbol = "node ";
    };
  };

  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history = {
      path = "${config.home.homeDirectory}/.zsh_history";
      size = 100000;
      save = 50000;
      share = true;
      ignoreDups = true;
      ignoreSpace = true;
      expireDuplicatesFirst = true;
      findNoDups = true;
      extended = true;
    };
    enableCompletion = true;
    completionInit = ''
      autoload -Uz compinit
      mkdir -p "$HOME/.cache/zsh"
      compinit -d "$HOME/.cache/zsh/zcompdump-$ZSH_VERSION"
    '';
    profileExtra = builtins.readFile ../config/zsh/zprofile;
    initContent = lib.mkAfter ''
      # Login shells already applied the path policy in .zprofile.
      if [[ ! -o login ]]; then
        source ${../config/zsh/zprofile}
      fi
      ${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin "source ${../config/zsh/ssh-agent.zsh}"}
      source ${../config/zsh/zshrc}
      source ${../config/zsh/fzf.zsh}
      if (( ! $+functions[prompt_starship_precmd] )); then
        source ${../config/zsh/prompt.zsh}
      fi
      if [[ -r ~/.localrc ]]; then source ~/.localrc; fi
    '';
  };
}
