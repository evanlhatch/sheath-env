# Shared binary cache configuration.
# This part is used by both the root devenv flake and the NixOS flake.
# Contains only cache URLs and keys - no NixOS-specific settings.
{ lib, ... }:
let
  cacheConfig = {
    substituters = [
      "https://cache.nixos.org/"
      "https://cosmic.cachix.org/"
      "https://nix-community.cachix.org"
      "https://nixpkgs-unfree.cachix.org"
      "https://niri.cachix.org"
      "https://cache.flox.dev"
    ];

    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "cosmic.cachix.org-1:Dya9IyXD4xdBehWjrkPv6rtxpmMdRel02smYzA85dPE="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "nixpkgs-unfree.cachix.org-1:hqvoInulhbV4nJ9yJOEr+4wxhDV4xq2d1DK7S6Nj6rs="
      "niri.cachix.org-1:Wv0OmO7PsuJ9DF2uJwCxq686GPipJHN14I8Z2Mth5Os="
      "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs="
    ];

    experimental-features = [
      "nix-command"
      "flakes"
      "ca-derivations"
    ];
  };
in
{
  # Export config as module arg for other flake parts (like nixos.nix or devenv.nix)
  _module.args.sheathCacheConfig = cacheConfig;
}
