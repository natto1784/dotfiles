{
  lib,
  pkgs,
  inputs,
  conf,
  ...
}:
let
  yamaf = inputs.filehost.packages.${pkgs.stdenv.hostPlatform.system}.yamaf.override {
    withCleanup = true;
  };
in
{
  systemd.services = rec {
    filehost = {
      enable = true;
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "simple";
        Environment = [
          "TITLE=nattofiles"
          "ROOT_DIR=/var/files"
          "INTERNAL_HOST=0.0.0.0"
          "INTERNAL_PORT=8000"
          "MAX_FILESIZE_MB=500"
          "MAX_FILEDAYS=1500"
          "MIN_FILEDAYS=60"
          "EXTERNAL_HAS_TLS=1"
          "EXTERNAL_HOST=f.${conf.network.addresses.domain.natto}"
        ];
        Restart = "on-failure";
        ExecStart = "${yamaf}/bin/yamaf";
      };
    };

    filehost-chutiya = lib.recursiveUpdate filehost {
      serviceConfig.Environment = [
        "TITLE=rxnd2 files"
        "ROOT_DIR=/var/chutiyafiles"
        "INTERNAL_HOST=0.0.0.0"
        "INTERNAL_PORT=8001"
        "MAX_FILESIZE_MB=500"
        "MAX_FILEDAYS=120"
        "MIN_FILEDAYS=1"
        "EXTERNAL_HAS_TLS=1"
        "EXTERNAL_HOST=f.${conf.network.addresses.domain.rxnd2}"
      ];
    };

    filehost-simmu = lib.recursiveUpdate filehost {
      serviceConfig.Environment = [
        "TITLE=simmu <3 files"
        "ROOT_DIR=/var/simmufiles"
        "INTERNAL_HOST=0.0.0.0"
        "INTERNAL_PORT=8002"
        "MAX_FILESIZE_MB=500"
        "MAX_FILEDAYS=120"
        "MIN_FILEDAYS=1"
        "EXTERNAL_HAS_TLS=1"
        "EXTERNAL_HOST=f.${conf.network.addresses.domain.simmu}"
      ];
    };
  };
}
