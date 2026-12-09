# System-level settings for every NixOS host. Hosts import this directory.
{ inputs, ... }:
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    ../common
    ./packages.nix
    ./runtime.nix
    ./virtualisation.nix
    ./postgresql.nix
    ./desktop-commander.nix
  ];

  nix.gc.dates = "weekly";
}
