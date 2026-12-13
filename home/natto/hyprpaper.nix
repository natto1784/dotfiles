{
  config,
  inputs,
  pkgs,
  ...
}:
{
  services.hyprpaper = {
    package = inputs.hyprpaper.packages.${pkgs.system}.hyprpaper;
    enable = true;

    settings =
      let
        wallpaper = "${config.home.homeDirectory}/wallpaper.png";
      in
      {
        preload = [ "${wallpaper}" ];
        wallpaper = [
          {
            monitor = "";
            path = "${wallpaper}";
          }
        ];
      };
  };
}
