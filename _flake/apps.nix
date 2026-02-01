{ lib, inputs, ... }:
{
  perSystem = { config, pkgs, system, ... }:
    let
      # Python 3.12 is explicitly preferred for development stability
      python3 = pkgs.python312;
      
      # Python environment with dependencies
      pythonEnv = python3.withPackages (ps: with ps; [
        typer
        rich
        protobuf
        # Add dagster dependencies in Phase 3
      ]);
      
      # Wrapper script for the CLI
      sheathCli = pkgs.writeShellApplication {
        name = "sheath";
        runtimeInputs = [
          pythonEnv
          pkgs.buf
          pkgs.process-compose
          pkgs.jujutsu # For jj commands
        ];
        text = ''
          # Set PYTHONPATH to include source and generated code
          export PYTHONPATH="${lib.cleanSource ../src/python}:${lib.cleanSource ../gen/python/pb}:$PYTHONPATH"
          exec ${pythonEnv}/bin/python -m sheath.cli "$@"
        '';
      };
    in
    {
      apps.sheath = {
        type = "app";
        program = "${sheathCli}/bin/sheath";
      };
      
      packages.sheath = sheathCli;
    };
}
