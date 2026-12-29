{ config, ... }:
{
  # Only these settings enter the Nix store. Nix resolves the optional
  # includes next to the user's nix.conf when it starts.
  xdg.configFile."nix/nix.conf".text = ''
    experimental-features = nix-command flakes
    max-jobs = auto
    cores = 0
    keep-derivations = true
    keep-outputs = true
    log-lines = 65535
    netrc-file = ${config.xdg.configHome}/nix/netrc
    !include caches.conf
    !include secrets.conf
  '';
}
