{
  lib,
  sheathConfig,
  sheathCacheConfig,
  ...
}:
let
  enabledProfiles = lib.filterAttrs (_: v: v) sheathConfig.profiles;
  profileModules = map (name: ../_profiles/${name}.nix) (lib.attrNames enabledProfiles);
in
{
  perSystem =
    { pkgs, ... }:
    let
      # Convert extra package names to actual packages
      extraPackages = lib.lists.forEach (sheathConfig.extra or []) (name: pkgs.${name});
    in
    {
      devenv.shells.default = {
        devenv.root =
          let
            envRoot = builtins.getEnv "PWD";
          in
          if envRoot != "" then envRoot else builtins.toString ../.;
        imports = profileModules;

        # Make sheathConfig available to all profile modules
        _module.args = {
          inherit sheathConfig;
        };

        packages = with pkgs; [
          infisical
          jujutsu
          copier
        ] ++ extraPackages;

        # Inject binary caches into the shell's environment
        env.NIX_CONFIG = ''
          substituters = ${lib.concatStringsSep " " sheathCacheConfig.substituters}
          trusted-public-keys = ${lib.concatStringsSep " " sheathCacheConfig.trusted-public-keys}
          experimental-features = ${lib.concatStringsSep " " sheathCacheConfig.experimental-features}
          builders-use-substitutes = true
          always-allow-substitutes = true
        '';

        enterShell = ''
          echo "🗡️  Sheath"
          echo "   profiles: ${toString (lib.attrNames enabledProfiles)}"
        '';
      };
    };
}
