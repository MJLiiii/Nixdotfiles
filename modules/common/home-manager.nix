# Home Manager runs as part of the system rebuild on both hosts.
# Each host names its own user and picks its platform's Home Manager entry:
#   home-manager.users.<name> = import ../../home/<platform>;
{ inputs, ... }:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    extraSpecialArgs = { inherit inputs; };
  };
}
