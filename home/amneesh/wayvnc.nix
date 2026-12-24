{
  pkgs,
  ...
}:
{
  services.wayvnc = rec {
    enable = true;
    autoStart = enable;
    settings = {
      address = "0.0.0.0";
      port = 5900;
    };
  };

  systemd.user.services.wayvnc.Service.ExecStart =
    pkgs.lib.mkForce "${pkgs.wayvnc}/bin/wayvnc --keyboard us-colemak_dh";
}
