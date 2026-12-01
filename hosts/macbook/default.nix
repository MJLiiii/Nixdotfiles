# Machine-specific nix-darwin settings for Apple Silicon macOS.
{ inputs, pkgs, ... }:
{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    ./homebrew.nix
    ./postgresql.nix
    ../../modules/shared/nix.nix
    ../../modules/shared/packages.nix
    ../../modules/shared/home-manager.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  system.primaryUser = "snuffred";
  system.stateVersion = 6;

  users.users.snuffred = {
    name = "snuffred";
    home = "/Users/snuffred";
  };

  home-manager.users.snuffred = import ../../home/darwin.nix;

  nix.gc.interval = {
    Weekday = 0;
    Hour = 3;
    Minute = 0;
  };

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    maple-mono.NF-CN-unhinted
  ];
}
