{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  inherit (inputs) nixgl;
  inherit (pkgs.stdenv.hostPlatform) system;
  inherit (inputs.hyprland.packages.${system}) hyprland;
  inherit (config.lib.nixGL) wrap;
in
{
  targets.genericLinux.nixGL = {
    packages = nixgl.packages;
    defaultWrapper = "mesa";
    offloadWrapper = "nvidiaPrime";
    prime.installScript = "nvidia";
  };

  home.packages = [ nixgl.packages.${system}.default ];

  # hyprland
  wayland.windowManager.hyprland.package = lib.mkForce (wrap hyprland);

  # hypridle
  services.hypridle.package = lib.mkForce (wrap pkgs.hypridle);

  # hyprpaper
  services.hyprpaper.package = lib.mkForce (wrap pkgs.hyprpaper);
}
