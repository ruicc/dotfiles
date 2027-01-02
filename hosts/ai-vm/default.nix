{ pkgs, ... }:
{
  imports = [ ../../nixos/hyperv.nix ];
  system.stateVersion = "26.11";
  networking.hostName = "ai-vm";
  networking.useDHCP = true;
  networking.firewall.enable = true;
  i18n.extraLocaleSettings.LC_CTYPE = "ja_JP.UTF-8";

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" ];
  };

  # Root uses the VM console. Only the operator can replace the SSH key.
  services.openssh = {
    enable = true;
    openFirewall = true;
    authorizedKeysInHomedir = false;
    authorizedKeysFiles = [ "/etc/ai-vm/%u.pub" ];
    settings = {
      AllowUsers = [ "agent" ];
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      AllowAgentForwarding = false;
      AllowTcpForwarding = false;
      X11Forwarding = false;
    };
  };

  programs.zsh.enable = true;
  users.users.agent = {
    isNormalUser = true;
    shell = pkgs.zsh;
  };
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.agent = {
      imports = [ ../../home/common.nix ../../home/ai.nix ];
      home.stateVersion = "26.11";
    };
  };
}
