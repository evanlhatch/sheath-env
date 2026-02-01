# sheath/_flake/tests.nix
#
# This flake part defines validation checks and tests for the project.
# These are executed when running `nix flake check`.
{
  self,
  lib,
  ...
}:
{
  perSystem =
    {
      pkgs,
      system,
      ...
    }:
    let
      # Filter NixOS configurations that match the current architecture.
      # This prevents trying to build x86_64-linux configs on aarch64-linux, etc.
      localNixosConfigs = lib.filterAttrs (_: cfg: cfg.pkgs.stdenv.hostPlatform.system == system) (
        self.nixosConfigurations or { }
      );

      # Create a check for each matching NixOS configuration.
      # This ensures the configuration is valid and evaluatable.
      nixosChecks = lib.mapAttrs' (name: cfg: {
        name = "nixos-config-${name}";
        value = cfg.config.system.build.toplevel;
      }) localNixosConfigs;
    in
    {
      # The 'checks' attribute contains derivations that must build for the check to pass.
      checks = {
        # Smoke test to ensure the environment is evaluatable and basic tools work.
        smoke-test = pkgs.runCommand "sheath-smoke-test" { } ''
          echo "Checking Sheath flake environment for system: ${system}"

          # Verify availability of core utilities
          ${pkgs.nix}/bin/nix --version

          echo "All basic checks passed."
          touch $out
        '';
      }
      // nixosChecks;
    };
}
