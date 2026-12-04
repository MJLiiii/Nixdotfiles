# Nix-native Zsh setup shared across NixOS (ms02) and macOS (macbook).
# Replaces Antidote with nixpkgs-managed plugins loaded in strict order.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    zsh-completions
  ];

  # fzf binary plus its Zsh key bindings: Ctrl-R history, Ctrl-T files, Alt-C cd.
  # fzf-tab below uses the same fzf.
  programs.fzf.enable = true;

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    history.path = "${config.home.homeDirectory}/.zsh_history";

    shellAliases = {
      ls = "ls --color";
    };

    # Load plugins in strict order after compinit:
    # 1. fzf-tab must load after compinit and before widget-wrapping plugins.
    # 2. spaceship-prompt sets the prompt.
    # 3. zsh-autosuggestions and fast-syntax-highlighting wrap ZLE widgets;
    #    fast-syntax-highlighting must be loaded last.
    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
      {
        name = "spaceship-prompt";
        src = pkgs.spaceship-prompt;
        file = "share/zsh/themes/spaceship.zsh-theme";
      }
      {
        name = "zsh-autosuggestions";
        src = pkgs.zsh-autosuggestions;
        file = "share/zsh-autosuggestions/zsh-autosuggestions.zsh";
      }
      {
        name = "fast-syntax-highlighting";
        src = pkgs.zsh-fast-syntax-highlighting;
        file = "share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh";
      }
    ];

    initContent = lib.mkMerge [
      (lib.mkOrder 550 ''
        # Add zsh-completions to fpath before compinit runs.
        fpath=("${pkgs.zsh-completions}/share/zsh/site-functions" $fpath)

        zstyle ':completion:*:descriptions' format '[%d]'
        zstyle ':completion:*' menu no
      '')
    ];
  };
}
