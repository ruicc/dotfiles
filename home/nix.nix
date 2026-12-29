{
  # Keep credentials outside Git and the Nix store.
  xdg.configFile."nix/nix.conf".text = ''
    !include secrets.conf
  '';
}
