{
  flake,
  pkgs,
  config,
  inputs,
  ...
}:
{
  home.packages =
    with pkgs;
    [
      # A/V, codec and media stuff
      ffmpeg-full
      wireplumber
      pulseaudio
      pavucontrol
      imagemagick

      # Utils
      fastfetch
      rage
      curl
      yt-dlp
      p7zip
      unrar
      vim
      (flake.packages.${system}.customscripts)
      cachix
      steam-run

      # GUI
      discord
      (thunar.override {
        thunarPlugins = [
          thunar-media-tags-plugin
          thunar-volman
          thunar-archive-plugin
        ];
      })
      xfconf
      tumbler
      qbittorrent
      # hexchat
      dunst
      zenity

      # Misc
      mailcap
      libsForQt5.qtstyleplugins
    ]
    ++ lib.optionals config.isLaptop [
      powertop
      undervolt
    ];
}
