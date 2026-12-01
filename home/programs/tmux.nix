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

      set-option -g status-position top
      set -g status-interval 5
    '';
  };
}
