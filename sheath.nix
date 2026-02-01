# Sheath Project Configuration
# Enable profiles to add capabilities to your development environment.
# NOTE: In future versions, `sheath init` will generate config files
# (pyproject.toml, buf.yaml, etc.) based on which profiles are enabled.
{
  profiles = {
    base = true;      # Core formatters and tools (always enabled)
    python = false;   # Python/uv environment
    rust = false;     # Rust/cargo environment
    go = false;       # Go environment
    proto = false;    # Protobuf/buf tooling + Zot registry
    nix-dev = false;  # Nix development tools
  };

  # UV dependency groups to sync (when python profile is enabled)
  uvGroups = [ "base" ];

  # Additional packages from nixpkgs (by attribute name)
  extra = [];

  # Which nixpkgs channel: version string (e.g. "25.11") or "unstable"
  channel = "unstable";

  # Set to false to skip NixOS-specific evaluations
  nixos = false;
}
