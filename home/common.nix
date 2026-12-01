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
      fzf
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
