# Shared user configuration for both NixOS (ms02) and macOS (macbook).
{ inputs, pkgs, ... }:
let
  agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [
    ./programs/neovim.nix
    ./programs/tmux.nix
    ./programs/zsh.nix
  ];

  home.stateVersion = "26.05";

  home.packages =
    (with pkgs; [
      ripgrep
      yazi
      duckdb
      iperf3

      # Toolchains. Python versions come from uv (`uv python install`), which
      # honours .python-version files.
      uv
      python3
      rustup
      pandoc
      z3

      # Haskell. stack fetches each project's GHC itself (through Nix on NixOS).
      stack
      cabal-install
      haskell-language-server
      ormolu
    ])
    ++ [
      # Coding agents from Numtide, updated faster than Nixpkgs. Keep them on
      # Numtide's own Nixpkgs pin for cache compatibility.
      agents.claude-code
      agents.codex
      agents.opencode2
      agents.antigravity-cli
    ];

  home.file.".gitconfig".source = ./files/gitconfig;
  home.file.".vimrc".source = ./files/vimrc;

  xdg.enable = true;
}
