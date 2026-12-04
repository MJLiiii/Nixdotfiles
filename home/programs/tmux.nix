{ ... }:
{
  programs.tmux = {
    enable = true;
    prefix = "C-s";
    mouse = true;
    terminal = "tmux-256color";
    extraConfig = ''
      unbind r
      bind r source-file ~/.config/tmux/tmux.conf

      # 24-bit colour for Neovim inside tmux. Rex's xterm-rex terminfo already
      # advertises it; this covers terminals that report xterm-256color.
      set -as terminal-features ",xterm-256color:RGB"

      set-option -g status-position top
      set -g status-interval 5
    '';
  };
}
