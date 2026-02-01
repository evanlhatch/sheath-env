{ pkgs
, lib
, ...
}:
let
  rustFlags = [
    # Faster linker (mold)
    "-C"
    "link-arg=-fuse-ld=mold"
    # Turn off LTO in dev for faster compiles
    "-C"
    "lto=off"
    # Maximum codegen units for parallelism
    "-C"
    "codegen-units=256"
  ];
in
{
  profiles.rust = {
    module = {
      enterShell = ''
        export DEVENV_ACTIVE_PROFILES="''${DEVENV_ACTIVE_PROFILES} 🦀 rust"
      '';

      # 1. Enable devenv's core Rust language support.
      languages.rust = {
        enable = true;
        mold.enable = true;
        rustflags = lib.concatStringsSep " " rustFlags;
      };

      # 2. Define the package set for the Rust stack.
      packages = with pkgs; [
        # Core dev tools
        cargo-watch
        cargo-edit
        cargo-outdated
        bacon
        sccache

        # Testing & benchmarking
        cargo-nextest
        cargo-hack
        cargo-bloat
        cargo-llvm-lines

        # Dependency management
        cargo-machete
      ];

      # 3. Configure environment variables for optimizations.
      env = {
        RUSTFLAGS = lib.concatStringsSep " " rustFlags;
        RUSTC_WRAPPER = "${pkgs.sccache}/bin/sccache";
      };

      # 4. Git hooks.
      git-hooks.hooks = {
        # Run tests before pushing.
        cargo-test = {
          enable = true;
          entry = "cargo nextest run";
          stages = [ "pre-push" ];
        };
        # Check for unused dependencies before committing.
        cargo-machete = {
          enable = true;
          entry = "cargo machete";
          stages = [ "pre-commit" ];
        };
      };
    };
  };
}
