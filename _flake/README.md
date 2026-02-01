# Custom Flake Modules and Helpers

This directory contains Nix modules used by `flake.nix` and `flake-parts` to organize the project's outputs (devenv shells, NixOS configurations, home-manager modules).

## Key Files
- `sheathlib.nix`: Core Nix library functions (e.g., recursive imports).
- `devenv.nix`: Entry point for all development shell configurations.
- `overlays.nix`: Place for custom packages and overrides.
