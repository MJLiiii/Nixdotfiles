# User packages installed only on macOS hosts (migrated from Homebrew).
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    bat
    bottom
    cmake
    epubcheck
    evil-helix
    luarocks
    maven
    jdk21
    netcat-gnu
    ocrmypdf
    poppler-utils
    python3Packages.pygments
    smartmontools
    typstyle
    universal-ctags

    # Toolchains.
    nodejs
    elan
    ruby_4_0
    jekyll
    systemc

    # Rocq/Coq: `rocqPackages.coq` provides both the rocq and the coq* command names.
    rocqPackages.coq
    rocqPackages.vsrocq-language-server
  ];
}
