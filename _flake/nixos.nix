{
  inputs,
  lib,
  sheathLib,
  ...
}:
let
  # Paths are relative to this file (_flake/nixos.nix)
  hostsDir = ../nixos/hosts;
  modulesDir = ../nixos/modules;

  # Pure host discovery (requires hosts/ directory to be git-tracked)
  hostNames = builtins.attrNames (builtins.readDir hostsDir);

  # Shared host options module - defines sheath.host.* options and wires them to NixOS config
  hostOptionsModule =
    {
      config,
      lib,
      hostName,
      ...
    }:
    with lib;
    {
      options.sheath.host = {
        username = mkOption {
          type = types.str;
          default = "evan";
          description = "Primary username for the host";
        };

        stateVersion = mkOption {
          type = types.str;
          default = "25.05";
          description = "NixOS state version for the host";
        };

        hostPlatform = mkOption {
          type = types.str;
          default = "x86_64-linux";
          description = "Host platform architecture";
        };

        insecurePackages = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "List of insecure packages to allow for this host";
        };
      };

      config = {
        # Wire sheath.host options to actual NixOS config
        networking.hostName = hostName;
        nixpkgs.hostPlatform = config.sheath.host.hostPlatform;
        nixpkgs.config.permittedInsecurePackages = config.sheath.host.insecurePackages;
        system.stateVersion = config.sheath.host.stateVersion;
      };
    };

  mkSystem =
    hostName:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs hostName; }; # PASS INPUTS TO MODULES
      modules = [
        # 1. Sheath Host Options (defines sheath.host.* and wires to NixOS)
        hostOptionsModule

        # 2. Host Specific Config
        (hostsDir + "/${hostName}")

        # 3. Heavy Inputs Modules
        inputs.disko.nixosModules.disko
        inputs.stylix.nixosModules.stylix
        inputs.home-manager.nixosModules.home-manager

        # 4. Core Sheath Modules
        {
          nixpkgs.config.allowUnfree = true;
          nixpkgs.overlays = [
            # Quickshell needs polkit in buildInputs for DMS auth agent
            (final: prev: {
              quickshell = prev.quickshell.overrideAttrs (old: {
                buildInputs = old.buildInputs ++ [ final.polkit ];
              });
            })
          ];
        }

        # 5. Auto-Import Sheath Modules
        # (This now includes _limine.nix, _netdata.nix etc.)
        { imports = sheathLib.autoImport (modulesDir + "/nixos"); }
        { imports = sheathLib.importDir modulesDir; }

        # 6. Home Manager Integration
        (
          { config, ... }:
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.users.${config.sheath.host.username} = {
              imports = sheathLib.autoImport (modulesDir + "/home");
            };
          }
        )

        # 7. Legacy User Config Support
        (
          { config, ... }:
          {
            _module.args.userCfg = {
              username = config.sheath.host.username;
              homeDirectory = "/home/${config.sheath.host.username}";
              nixosConfigDir = "/home/${config.sheath.host.username}/sheath/nixos";
            };
          }
        )
      ];
    };
in
{
  flake.nixosConfigurations = lib.genAttrs hostNames mkSystem;
}
