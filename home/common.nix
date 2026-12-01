# Shared user configuration for both NixOS (ms02) and macOS (macbook).
{ pkgs, ... }:
{
  imports = [
    ./neovim.nix
    ./tmux.nix
    ./zsh.nix
  ];

  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    fzf
    ripgrep
  ];

  home.file.".gitconfig".source = ./files/gitconfig;
  home.file.".vimrc".source = ./files/vimrc;

  xdg.enable = true;
}
