{ pkgs, ... }:
{
  packages = with pkgs; [
    # Formatters
    dprint
    dprint-plugins.dprint-plugin-dockerfile
    dprint-plugins.dprint-plugin-json
    dprint-plugins.dprint-plugin-markdown
    dprint-plugins.dprint-plugin-ruff
    dprint-plugins.dprint-plugin-toml
    dprint-plugins.dprint-plugin-typescript
    dprint-plugins.g-plane-malva
    dprint-plugins.g-plane-markup_fmt
    dprint-plugins.g-plane-pretty_yaml

    # Core CLI
    jujutsu
    minijinja
    prek
    treefmt
    watchexec
  ];

  difftastic.enable = true;
  dotenv.enable = false;

  treefmt = {
    enable = false;
    config = {
      settings.global.excludes = [
        ".devenv"
        ".direnv"
        ".venv"
        "result"
      ];
    };
  };

  git-hooks.hooks = {
    treefmt.enable = true;
  };
}
