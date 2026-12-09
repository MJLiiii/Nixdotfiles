# System-wide tools for NixOS hosts: hardware, networking, and server toolchains.
# Tools wanted on both hosts belong in home/common/packages.nix.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Server administration and hardware
    curl
    wget
    htop
    btop
    rsync
    jq
    pciutils
    usbutils
    ethtool
    smartmontools
    fastfetch
    docker-compose

    # Toolchains and libraries (gcc comes from home/programs/neovim.nix)
    pkg-config
    llvm
    lua
    ncurses
    xorg-server
    openjdk
    sqlite

    # Provers
    cvc5
    rocq-core
  ];
}
