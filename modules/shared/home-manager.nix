# Home Manager runs as part of the system rebuild on both hosts.
# Import it from the host, which names its own user:
#   home-manager.users.<name> = import ../../home/<platform>.nix;
{ inputs, ... }:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    extraSpecialArgs = { inherit inputs; };
  };
}
