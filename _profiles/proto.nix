# this will relate to creation and management of the buf yaml, buf.gen.yaml, protoc plugin support


{ pkgs, ... }:
{
  imports = [ ./base.nix ];

  packages = with pkgs; [
    buf
    protobuf
    protoc-gen-doc

    # schema registry
    oras
    skopeo
    regctl
    nerdctl

    # Zot OCI Registry
    zot
  ];

  # Zot is the local OCI registry for artifacts (config, schemas, images)
  processes.zot = {
    exec = "zot serve ${./zot-config.json}";
    process-compose = {
      health_check = {
        test = [ "CMD-SHELL" "curl --fail http://127.0.0.1:5000/v2/ || exit 1" ];
        interval = "1s";
        timeout = "1s";
        retries = 3;
      };
    };
  };

  processes.dagster = {
    exec = ''
      export PYTHONPATH="../src/python:../gen/python/pb:$PYTHONPATH"
      dagster dev -m src.pipeline -h 127.0.0.1 -p 3000
    '';
    process-compose = {
      depends_on = {
        zot = {
          condition = "process_healthy";
        };
      };
    };
  };
}
