{ pkgs, lib, ... }:
{
  home.packages = [ pkgs.git ];
  home.file.".gitconfig".source = ../config/gitconfig;

  home.activation.keepGitIdentity = lib.hm.dag.entryBetween
    [ "linkGeneration" ] [ "writeBoundary" ] ''
      run ${pkgs.coreutils}/bin/env PATH=${lib.makeBinPath [ pkgs.git pkgs.coreutils ]} \
        ${pkgs.bash}/bin/bash ${../scripts/git-identity.sh}
    '';
}
