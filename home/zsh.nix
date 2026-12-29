{ config, lib, ... }:
{
  home.sessionVariables = {
    EDITOR = "vim";
    LANG = "ja_JP.UTF-8";
    ANDROID_HOME = "${config.home.homeDirectory}/Library/Android/sdk";
  };

  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    history.path = "${config.home.homeDirectory}/.zsh_history";
    oh-my-zsh = {
      enable = true;
      plugins = [ "git" ];
      theme = "steeef_custom";
      custom = "${../config/zsh/oh-my-zsh}";
    };
    profileExtra = builtins.readFile ../config/zsh/zprofile;
    initContent = lib.mkAfter ''
      # Login shells already applied the path policy in .zprofile.
      if [[ ! -o login ]]; then
        source ${../config/zsh/zprofile}
      fi
      source ${../config/zsh/ssh-agent.zsh}
      source ${../config/zsh/zshrc}
      source ${../config/zsh/fzf.zsh}
      if [[ -r ~/.localrc ]]; then source ~/.localrc; fi
    '';
  };
}
