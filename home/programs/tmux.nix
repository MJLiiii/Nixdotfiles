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

      # 24-bit colour for Neovim inside tmux (outer terminal: Ghostty or SSH).
      set -as terminal-features ",xterm-ghostty:RGB,xterm-256color:RGB"

      set-option -g status-position top
      set -g status-interval 5
    '';
  };
}
