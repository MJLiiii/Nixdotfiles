# Minimal system-wide tools on both hosts, available to root as well.
# Everyday development tools are per-user: see home/common/packages.nix.
{ pkgs, ... }:
{
  programs.zsh.enable = true;

  environment.systemPackages = with pkgs; [
    git
    vim
    nixfmt
    nixd
  ];
}
