{
  pkgs,
  lib,
  config,
  ...
}:
let
  webex = pkgs.webex;
  webexBin = "${webex}/opt/Webex/bin/CiscoCollabHost";
  webexIcon = "${webex}/opt/Webex/bin/sparklogosmall.png";
in
{
  home.packages = [ webex ];

  xdg.enable = true;

  xdg.desktopEntries.webex = {
    name = "Webex";
    genericName = "Webex";
    comment = "Webex";
    exec = "env QT_QPA_PLATFORM=wayland ${webexBin} %U";
    terminal = false;
    type = "Application";
    icon = webexIcon;
    categories = [
      "Utility"
      "Application"
    ];
    mimeType = [
      "x-scheme-handler/webexteams"
      "x-scheme-handler/ciscospark"
      "x-scheme-handler/webex"
    ];
  };
}
