{
  description = "ms02 NixOS and user dotfiles";

  # Optional cache hints for first builds: opt in with --accept-flake-config.
  # After activation, modules/nix.nix sets this cache system-wide.
  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    llm-agents.url = "github:numtide/llm-agents.nix";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex.url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
    alyosha.url = "git+file:///home/mjli/Projects/Alyosha";
  };

  outputs =
    {
      nixpkgs,
      disko,
      home-manager,
      llm-agents,
      rex,
      alyosha,
      ...
    }:
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;

      nixosConfigurations.ms02 = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          llmAgents = llm-agents;
        };
        modules = [
          disko.nixosModules.disko
          rex.nixosModules.default
          alyosha.nixosModules.container
          {
            services.alyosha = {
              enable = true;
              user = "mjli";
              externalInterface = "enp4s0";
              memoryMax = "12G";
              telegram.enable = true;
              qq.enable = true;
            };
            containers.alyosha.config.networking = {
              useHostResolvConf = false;
              nameservers = [
                "62.179.104.196"
                "213.46.228.196"
              ];
            };
          }
          ./hosts/ms02/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "before-home-manager";
            home-manager.users.mjli = import ./home;
          }
        ];
      };
    };
}
