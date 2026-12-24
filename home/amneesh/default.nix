{
  inputs,
  pkgs,
  config,
  ...
}:
{
  home = {
    homeDirectory = "/home/amneesh";
    username = "amneesh";
    stateVersion = "24.05";
  };

  home.sessionVariables.XDG_DATA_DIRS = pkgs.lib.mkForce "${config.home.homeDirectory}/.nix-profile/share:${config.home.homeDirectory}/.local/share:/nix/var/nix/profiles/default/share:/usr/local/share:/usr/share";

  targets.genericLinux.enable = true;

  imports = [
    ./pkgs.nix
    ./nixgl.nix
    ./screen.nix
    ./wayvnc.nix
    ./filehost.nix
    ./webex.nix

    # From personal
    ../natto/ags
    ../natto/emacs.nix
    ../natto/browser.nix
    ../natto/dunst.nix
    ../natto/gtk.nix
    ../natto/cursor.nix
    ../natto/wayland.nix
    ../natto/hypridle.nix
    ../natto/hyprlock.nix
    ../natto/hyprpaper.nix
    ../natto/hyprland.nix
    ../natto/tofi.nix
    ../natto/foot.nix
    ../natto/pdf.nix
  ];
}
