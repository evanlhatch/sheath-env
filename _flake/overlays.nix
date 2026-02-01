# Custom overlays for Sheath
# This file is a placeholder for any package overrides or custom derivations.
{ lib, ... }:
{
  flake = {
    # Define overlays here. They can be consumed by NixOS or home-manager configurations.
    overlays = {
      default = final: prev: {
        # Minimal Zot build (default configuration)
        # : package
        zot = final.callPackage ../_pkgs/zot { };

        # Full Zot build (all features enabled)
        # : package
        zot-full = final.callPackage ../_pkgs/zot { enableMinimal = false; };
      };
    };
  };

  perSystem =
    { pkgs
    , system
    , ...
    }:
    {
      packages = {
        inherit (pkgs) zot zot-full;
      };
      # You can also apply overlays to the pkgs used within flake-parts 'perSystem' context if needed.
      # _module.args.pkgs = import inputs.nixpkgs {
      #   inherit system;
      #   overlays = [ self.overlays.default ];
      #   config.allowUnfree = true;
      # };
    };
}
