{ lib }:
rec {
  # Robust, native file discovery.
  # Filters for .nix files and ignores .backup/.bak files.
  # Files starting with "_" are helper/library files, not modules - excluded from auto-import.
  getModulePaths =
    path:
    let
      files = lib.filesystem.listFilesRecursive path;
    in
    lib.filter
      (
        file:
        let
          name = baseNameOf (toString file);
        in
        lib.hasSuffix ".nix" name
        && !(lib.hasPrefix "_" name)
        && !(lib.hasSuffix ".backup" name)
        && !(lib.hasSuffix ".bak" name)
      )
      files;

  # Recursive import: Imports everything in the tree.
  autoImport = path: map import (getModulePaths path);

  # Flat import: Imports only .nix files in the immediate directory.
  # Useful for importing the _flake/ parts themselves.
  importDir =
    path:
    lib.pipe (builtins.readDir path) [
      (lib.filterAttrs (n: t: t == "regular" && lib.hasSuffix ".nix" n && n != "sheathlib.nix"))
      lib.attrNames
      (map (name: path + ("/" + name)))
    ];
}
