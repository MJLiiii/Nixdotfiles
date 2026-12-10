# User packages installed on every host.
# Platform-only tools go in home/<platform>/packages.nix; tools that exist only
# to serve one program (e.g. Neovim's LSPs) go in home/programs/<program>.nix.
{ inputs, pkgs, ... }:
let
  agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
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

      # Lean 4. elan installs whatever toolchain a project's lean-toolchain
      # names (Nixpkgs patches it so downloaded toolchains run on NixOS).
      elan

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
}
