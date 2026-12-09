# System-level settings shared by every host (NixOS and nix-darwin).
# Imported by modules/nixos and modules/darwin; hosts never import it directly.
{ ... }:
{
  imports = [
    ./nix.nix
    ./packages.nix
    ./home-manager.nix
  ];
}
