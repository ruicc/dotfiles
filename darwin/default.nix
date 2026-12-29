{
  imports = [ ./nix.nix ];
  # Stock macOS bashrc with two Nix installer hooks on this Mac.
  environment.etc."bashrc".knownSha256Hashes = [
    "e66215ba93a15bfde071819c80073a333be39606dd7ec2b508e8333855d13b8b"
  ];
}
