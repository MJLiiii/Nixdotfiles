# The macbook: Apple Silicon macOS managed by nix-darwin.
# Only machine identity and the user live here; shared behaviour is in
# modules/darwin (system) and home/darwin (user).
{ ... }:
{
  imports = [ ../../modules/darwin ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  system.primaryUser = "snuffred";
  system.stateVersion = 6;

  users.users.snuffred = {
    name = "snuffred";
    home = "/Users/snuffred";
  };

  home-manager.users.snuffred = import ../../home/darwin;
}
