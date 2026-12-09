# System-level settings for every nix-darwin host. Hosts import this directory.
{ inputs, pkgs, ... }:
{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    ../common
    ./homebrew.nix
    ./postgresql.nix
  ];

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
