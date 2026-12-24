{
  pkgs,
  inputs,
  ...
}:
let
  hostname = "nightbug";
  yamaf = inputs.filehost.packages.${pkgs.system}.yamaf.override { withCleanup = true; };
in
{
  systemd.user.services.filehost = {
    Service = {
      Type = "simple";
      Environment = [
        "TITLE=${hostname}"
        "INTERNAL_HOST=0.0.0.0"
        "INTERNAL_PORT=80"
        "MAX_FILESIZE_MB=10000"
        "EXTERNAL_HOST=${hostname}"
      ];
      Restart = "on-failure";
      ExecStart = "${yamaf}/bin/yamaf";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
