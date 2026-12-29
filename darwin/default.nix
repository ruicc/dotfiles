{ config, options, ... }:
{
  imports = [ ./nix.nix ];
  # The primary user's Oh My Zsh initializes both the prompt and completion.
  programs.zsh = {
    enableGlobalCompInit = false;
    promptInit = ''
      if [[ $USERNAME != ${config.system.primaryUser} ]]; then
        ${options.programs.zsh.promptInit.default}
        autoload -U compinit && compinit
      fi
    '';
  };

  # Stock macOS bashrc with two Nix installer hooks on this Mac.
  environment.etc."bashrc".knownSha256Hashes = [
    "e66215ba93a15bfde071819c80073a333be39606dd7ec2b508e8333855d13b8b"
  ];
}
