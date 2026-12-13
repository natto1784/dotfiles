{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Wine and games and stuff
    wineWow64Packages.stable
    steam
    winetricks
    # lutris
    # inputs.nix-gaming.packages.${pkgs.system}.osu-lazer-bin
  ];

  programs.mangohud.enable = true;
}
