# Neovim plugins use lazy.nvim; external tools are installed by Nix.
{ lib, pkgs, ... }:
{
  home.packages =
    (with pkgs; [
      neovim
      gnumake
      tree-sitter
      fd
      lazygit
      gh
      unzip
      lua-language-server
      clang-tools
      pyright
      stylua
      black
      isort
      # rustfmt comes from rustup so it matches the active toolchain, and
      # ormolu from the Haskell toolchain in home/common/packages.nix.
      prettier
      shfmt
      taplo
      tex-fmt
      selene
      ruff
      eslint_d
      markdownlint-cli
      shellcheck
      yamllint
      vim-vint
      proselint
    ])
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      pkgs.gcc
    ];

  xdg.configFile."nvim" = {
    source = ../files/nvim;
    # Individual files are linked so lazy-lock.json stays writable and local.
    recursive = true;
  };
}
