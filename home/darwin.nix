# Personal settings for snuffred on macOS; applied with the nix-darwin rebuild.
{ lib, pkgs, ... }:
let
  rocqVersion = lib.versions.majorMinor pkgs.rocqPackages.coq.version;
in
{
  imports = [ ./common.nix ];

  home.username = "snuffred";
  home.homeDirectory = "/Users/snuffred";

  # macOS-only command-line tools, migrated from Homebrew.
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

    # Toolchains; Haskell comes from ghcup's own installer.
    nodejs
    elan
    ruby_4_0
    jekyll
    systemc

    # Rocq/Coq: `rocqPackages.coq` provides both the rocq and the coq* command names.
    rocqPackages.coq
    rocqPackages.vsrocq-language-server
  ];

  home.sessionVariables = {
    # Let rocq/coqc and vsrocqtop find the standard library outside nix-shell.
    ROCQPATH = "${pkgs.rocqPackages.stdlib}/lib/coq/${rocqVersion}/user-contrib";
    SYSTEMC_HOME = "${pkgs.systemc}";
    # Nix's Ruby is read-only, so `gem install` goes to the home directory.
    GEM_HOME = "$HOME/.local/share/gem/ruby/4.0.0";
  };

  home.sessionPath = [
    "$HOME/.local/bin" # uv tools and uv-managed python
    "$HOME/.cargo/bin" # cargo install
    "$HOME/.local/share/gem/ruby/4.0.0/bin" # gem install
    "$HOME/.ghcup/bin" # ghcup, ghc, cabal, hls, stack
  ];

  home.file.".aerospace.toml".source = ./files/aerospace.toml;
  home.file.".ideavimrc".source = ./files/ideavimrc;
  xdg.configFile."ghostty/config".source = ./files/ghostty/config;

  # macOS-specific login shell environment (Homebrew for casks, OrbStack).
  programs.zsh.profileExtra = lib.mkAfter ''
    if [[ -x /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    fi

    # OrbStack command-line tools and integration.
    source "$HOME/.orbstack/shell/init.zsh" 2>/dev/null || :
  '';
}
