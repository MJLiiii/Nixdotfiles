# User settings for macOS hosts; applied with the nix-darwin rebuild.
{ lib, pkgs, ... }:
let
  rocqVersion = lib.versions.majorMinor pkgs.rocqPackages.coq.version;
in
{
  imports = [
    ./packages.nix
    ../common
  ];

  home.sessionVariables = {
    # Let rocq/coqc and vsrocqtop find the standard library outside nix-shell.
    ROCQPATH = "${pkgs.rocqPackages.stdlib}/lib/coq/${rocqVersion}/user-contrib";
    SYSTEMC_HOME = "${pkgs.systemc}";
    # Nix's Ruby is read-only, so `gem install` goes to the home directory.
    GEM_HOME = "$HOME/.local/share/gem/ruby/4.0.0";
  };

  # Ends up as: ~/.local/bin, ~/.cargo/bin (from home/common), gem bin.
  home.sessionPath = lib.mkMerge [
    (lib.mkBefore [ "$HOME/.local/bin" ]) # uv tools and uv-managed python
    [ "$HOME/.local/share/gem/ruby/4.0.0/bin" ] # gem install
  ];

  home.file.".aerospace.toml".source = ../files/aerospace.toml;
  home.file.".ideavimrc".source = ../files/ideavimrc;

  # macOS-specific login shell environment (Homebrew for casks, OrbStack).
  programs.zsh.profileExtra = lib.mkAfter ''
    if [[ -x /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    fi

    # OrbStack command-line tools and integration.
    source "$HOME/.orbstack/shell/init.zsh" 2>/dev/null || :
  '';
}
