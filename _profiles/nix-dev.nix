{ pkgs, ... }:
{
  imports = [ ./base.nix ];

  packages = with pkgs; [
    nil
    nixpkgs-fmt
    nix-tree
    nix-diff
    nvd
    statix
    deadnix
  ];

  languages.nix.enable = true;
}
