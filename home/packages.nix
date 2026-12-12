# Every user package, for both hosts. Three lists: shared, Linux-only, macOS-only.
# Tools that exist only to serve one program (e.g. Neovim's LSPs) live with that
# program in home/<program>.nix; system-wide tools are in modules/.
{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  home.packages =
    # Shared by both hosts.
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
    ]

    # Linux (ms02) only.
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux (
      with pkgs;
      [
        # Toolchains and libraries (gcc comes from home/neovim.nix).
        pkg-config
        llvm
        lua
        ncurses
        xorg-server
        openjdk
        sqlite

        # Provers.
        cvc5
        rocq-core
      ]
    )

    # macOS (macbook) only; migrated from Homebrew.
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin (
      with pkgs;
      [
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
        ruby_4_0
        jekyll
        systemc

        # Rocq/Coq: `rocqPackages.coq` provides both the rocq and the coq* command names.
        rocqPackages.coq
        rocqPackages.vsrocq-language-server
      ]
    );
}
