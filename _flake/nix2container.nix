{ inputs, self, ... }:
{
  flake = {
    # Expose the overlay so it can be added to NixOS configurations explicitly
    # usage: nixpkgs.overlays = [ inputs.self.overlays.nix2container ];
    # overlays.nix2container = inputs.nix2container.overlays.default;
  };

  perSystem =
    { system, ... }:
    {
      # Configure pkgs within the flake (e.g. for devshells) to include nix2container
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [
          self.overlays.default
        ];
        config.allowUnfree = true;
      };
    };
}
