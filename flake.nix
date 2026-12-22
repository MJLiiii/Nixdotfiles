{
  description = "ms02 NixOS, macbook nix-darwin, and shared user dotfiles";

  # Optional cache hints for first builds: opt in with --accept-flake-config.
  # After activation, modules/common.nix sets this cache system-wide.
  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex.url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
    zosima = {
      url = "github:MJLiiii/Zosima";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # Hosts import the input modules they need; `inputs` reaches every system
  # and Home Manager module through specialArgs.
  outputs =
    {
      nixpkgs,
      nixpkgs-darwin,
      nix-darwin,
      ...
    }@inputs:
    {
      # `nix fmt` with no arguments formats every Nix file in the repository.
      formatter = {
        x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
        aarch64-darwin = nixpkgs-darwin.legacyPackages.aarch64-darwin.nixfmt-tree;
      };

      nixosConfigurations.ms02 = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [ ./hosts/ms02 ];
      };

      darwinConfigurations.macbook = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs; };
        modules = [ ./hosts/macbook ];
      };
    };
}
