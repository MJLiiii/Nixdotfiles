# User settings (Home Manager) for both hosts; applied with the system rebuild.
# Hosts point their user here: home-manager.users.<name> = import ../../home;
# Platform-only settings sit in the `lib.mkIf isLinux` / `isDarwin` blocks below.
{ lib, pkgs, ... }:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;
  rocqVersion = lib.versions.majorMinor pkgs.rocqPackages.coq.version;
in
{
  imports = [
    ./packages.nix
    ./neovim.nix
    ./zsh.nix
  ];

  config = lib.mkMerge [
    # Both hosts.
    {
      home.stateVersion = "26.05";

      # Ends up as: ~/.local/bin (macOS), ~/.cargo/bin, gem bin (macOS).
      home.sessionPath = [
        "$HOME/.cargo/bin" # cargo install
      ];

      home.file.".gitconfig".source = ./files/gitconfig;
      home.file.".vimrc".source = ./files/vimrc;

      xdg.enable = true;
    }

    # Linux (ms02) only.
    (lib.mkIf isLinux {
      # Reference the existing private key; never copy it into this repository.
      home.file.".ssh/config".text = ''
        Host github.com
          HostName github.com
          User git
          IdentityFile ~/.ssh/id_ed25519
          IdentitiesOnly yes
      '';
    })

    # macOS (macbook) only.
    (lib.mkIf isDarwin {
      home.sessionVariables = {
        # Let rocq/coqc and vsrocqtop find the standard library outside nix-shell.
        ROCQPATH = "${pkgs.rocqPackages.stdlib}/lib/coq/${rocqVersion}/user-contrib";
        SYSTEMC_HOME = "${pkgs.systemc}";
        # Nix's Ruby is read-only, so `gem install` goes to the home directory.
        GEM_HOME = "$HOME/.local/share/gem/ruby/4.0.0";
      };

      home.sessionPath = lib.mkMerge [
        (lib.mkBefore [ "$HOME/.local/bin" ]) # uv tools and uv-managed python
        [ "$HOME/.local/share/gem/ruby/4.0.0/bin" ] # gem install
      ];

      home.file.".aerospace.toml".source = ./files/aerospace.toml;
      home.file.".ideavimrc".source = ./files/ideavimrc;

      # macOS-specific login shell environment (Homebrew for casks, OrbStack).
      programs.zsh.profileExtra = lib.mkAfter ''
        if [[ -x /opt/homebrew/bin/brew ]]; then
          eval "$(/opt/homebrew/bin/brew shellenv)"
        fi

        # OrbStack command-line tools and integration.
        source "$HOME/.orbstack/shell/init.zsh" 2>/dev/null || :
      '';
    })
  ];
}
