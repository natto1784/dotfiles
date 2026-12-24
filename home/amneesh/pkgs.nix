{
  pkgs,
  inputs,
  ...
}:
{

  xdg.mime.enable = true;
  programs = {
    bash.enable = true;
  };

  home.packages = with pkgs; [
    texliveSmall
    github-cli
    cmake
    corkscrew
    dtc
    file
    git-repo
    htop
    libreoffice
    llvmPackages.clang
    (nattovim.override { nvimPackage = inputs.nvim-overlay.packages.${pkgs.system}.neovim; })
    meson
    ninja
    nodejs_24
    p7zip
    thunar
    thunderbird
    wget
  ];
}
