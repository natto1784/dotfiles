{ ... }:
{
  home = {
    homeDirectory = "/home/natto";
    username = "natto";
    stateVersion = "26.11";
  };

  imports = [
    ./email.nix
    ./pass.nix
    ./browser.nix
    ./pdf.nix
    ./mpv.nix
    ./pkgs.nix
    ./stuff.nix
    ./gtk.nix
    ./dunst.nix
    ./git.nix
    ./music.nix
    ./zsh.nix
    ./games.nix
    ./cursor.nix
    ./emacs.nix

    # when xserver
    # ./xsession.nix

    # when wayland
    ./wayland.nix
    ./xdg.nix
    ./hyprpaper.nix
    ./hyprlock.nix
    ./hypridle.nix
    ./hyprland.nix
    ./foot.nix
    ./tofi.nix
    ./ags
  ];
}
