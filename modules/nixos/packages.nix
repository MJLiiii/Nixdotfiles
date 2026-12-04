# ms02-only system-wide tools: hardware, networking, and server toolchains.
# Tools wanted on both hosts belong in home/common.nix.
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

    # Terminfo for SSH sessions from Ghostty on the macbook (TERM=xterm-ghostty).
    ghostty.terminfo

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
