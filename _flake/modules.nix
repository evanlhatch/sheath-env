# sheath/_flake/modules.nix
#
# This flake part dynamically discovers and exports NixOS and Home Manager modules
# as named flake outputs.
#
# PURPOSE:
# 1. Introspection: Supports tools like `flake-info` (nixos-search) and `nix flake show`
#    by enumerating available modules.
# 2. Reusability: Allows other flakes to import specific modules via
#    `sheath.nixosModules.<name>` instead of importing the entire system.
# 3. Documentation: Standardizes module names based on their filesystem path.
{ lib
, sheathLib
, ...
}:
let
  nixosModulesDir = ../nixos/modules/nixos;
  homeModulesDir = ../nixos/modules/home;

  # Helper to transform a file path into a clean flake module name
  # Example: "nixos/modules/nixos/base-desktop/base-desktop.nix" -> "base-desktop"
  # Example: "nixos/modules/nixos/de/niri.nix" -> "de-niri"
  pathToName = baseDir: path:
    let
      relPath = lib.removePrefix (toString baseDir + "/") (toString path);
      noExt = lib.removeSuffix ".nix" relPath;
      # If the file is a 'default.nix' inside a directory, use the directory name
      cleanPath =
        if lib.hasSuffix "/default" noExt
        then lib.removeSuffix "/default" noExt
        else noExt;
    in
    builtins.replaceStrings [ "/" ] [ "-" ] cleanPath;

  # Discover and map modules to an attribute set using getModulePaths
  # so that we have access to the path for naming before importing.
  mapModules = dir:
    lib.listToAttrs (
      map
        (modPath: {
          name = pathToName dir modPath;
          value = import modPath;
        })
        (sheathLib.getModulePaths dir)
    );
in
{
  flake = {
    # Exports for NixOS system configurations
    nixosModules = mapModules nixosModulesDir;

    # Exports for Home Manager configurations
    homeModules = mapModules homeModulesDir;
  };
}
