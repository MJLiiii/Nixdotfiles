# User settings shared by every host (NixOS and macOS).
# Imported by home/linux and home/darwin; hosts never import it directly.
{ ... }:
{
  imports = [
    ./packages.nix
    ../programs/neovim.nix
    ../programs/zsh.nix
  ];

  home.stateVersion = "26.05";

  home.sessionPath = [
    "$HOME/.cargo/bin" # cargo install
  ];

  home.file.".gitconfig".source = ../files/gitconfig;
  home.file.".vimrc".source = ../files/vimrc;

  xdg.enable = true;
}
