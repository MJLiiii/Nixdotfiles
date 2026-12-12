# System-level settings shared by both hosts (NixOS and nix-darwin).
# Imported by modules/nixos.nix and modules/darwin.nix; hosts never import it.
{ inputs, pkgs, ... }:
{
  # Nix features, binary cache, and store maintenance. The garbage-collection
  # schedule differs per platform: see modules/<platform>.nix.
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };
    gc = {
      automatic = true;
      options = "--delete-older-than 30d";
    };
    optimise.automatic = true;
  };

  # Minimal system-wide tools, available to root as well. Everyday development
  # tools are per-user: see home/packages.nix.
  programs.zsh.enable = true;
  environment.systemPackages = with pkgs; [
    git
    vim
    nixfmt
    nixd
  ];

  # Home Manager runs as part of the system rebuild. Each host names its user:
  #   home-manager.users.<name> = import ../../home;
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    extraSpecialArgs = { inherit inputs; };
  };
}
