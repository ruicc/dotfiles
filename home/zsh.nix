{ config, lib, ... }:
{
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
      source ${../config/zsh/ssh-agent.zsh}
      source ${../config/zsh/zshrc}
      source ${../config/zsh/fzf.zsh}
      if [[ -r ~/.localrc ]]; then source ~/.localrc; fi
    '';
  };
}
