{ pkgs
, lib
, config
, sheathConfig
, ...
}:
{
  imports = [ ./base.nix ];

  enterShell = ''
    echo "   🐍 Python"
  '';

  env.UV_PYTHON_DOWNLOADS = "never";
  env.UV_PYTHON_PREFERENCE = lib.mkForce "managed";
  env.UV_PROJECT_ENVIRONMENT = lib.mkForce "${config.env.DEVENV_ROOT}/.venv";

  languages.python = {
    enable = true;
    uv = {
      enable = true;
      sync = {
        enable = true;
        groups = sheathConfig.uvGroups or [ "base" ];
        arguments = [
          "--active"
          "--project"
          "${config.env.DEVENV_ROOT}"
        ];
      };
    };
  };

  packages = with pkgs; [ ruff ];

  git-hooks.hooks = {
    ruff.enable = true;
  };



  # Subprofiles for variants
  profiles.marimo = {
    extends = [ "default" ];
    module = {
      languages.python.uv.sync.groups = [
        "base"
        "marimo"
      ];
      packages = with pkgs; [ duckdb ];
    };
  };

  profiles.dagster = {
    extends = [ "default" ];
    module = {
      languages.python.uv.sync.groups = [
        "base"
        # "marimo"
        "dagster"
      ];
    };
  };

  profiles.fastapi = {
    extends = [ "default" ];
    module = {
      languages.python.uv.sync.groups = [
        "base"
        "fastapi"
      ];
      packages = with pkgs; [ atlas ];
    };
  };
}
