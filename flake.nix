{
  description = "ms02 NixOS, macbook nix-darwin, and shared user dotfiles";

  # Optional cache hints for first builds: opt in with --accept-flake-config.
  # After activation, modules/nix.nix (NixOS) and hosts/macbook/configuration.nix
  # (macOS) set this cache system-wide.
  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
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
    alyosha.url = "github:MJLiiii/Alyosha";
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-darwin,
      nix-darwin,
      disko,
      home-manager,
      llm-agents,
      rex,
      alyosha,
      ...
    }:
    {
      formatter = {
        x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
        aarch64-darwin = nixpkgs-darwin.legacyPackages.aarch64-darwin.nixfmt;
      };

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
              owner = "mjli";
              externalInterface = "enp4s0";
              memoryMax = "12G";
              telegram.enable = true;
              qq.enable = true;
              nameservers = [
                "62.179.104.196"
                "213.46.228.196"
              ];
              # Alyosha's settings, as /etc/alyosha/config.toml in the
              # container. No secrets here: set those with `alyosha secret set`.
              settings = {
                timezone = "Europe/Amsterdam";
                model = {
                  provider = "chatgpt";
                  api = "codex";
                  name = "gpt-6.2-sol";
                  effort = "high";
                };
                gateway.url = "http://127.0.0.1:18787";
                # Voice messages and videos' sound, through GPROXY with an
                # OpenAI API key; `alyosha gateway login` sets the key.
                media.transcribe_provider = "openai";
                approvals.timeout_minutes = 60;
                telegram.owner_id = 5140983864;
                qq = {
                  app_id = "1906536497";
                  owner_openid = "D455BF5FF898E3AA17124665509E0B1F";
                  trusted_groups = {
                    dev = "12D5F61BED16A072D96DB3D9E04A7B3D";
                    friends = "B86A3AA0965D904AA2E84A3F28C1F469";
                  };
                };
                guest.mcp_servers = [ "search" ];
                mcp.servers = {
                  schedule.command = "alyosha-schedule";
                  search = {
                    command = "open-websearch";
                    tools = [ "search" ];
                    env = {
                      MODE = "stdio";
                      SEARCH_MODE = "request";
                      DEFAULT_SEARCH_ENGINE = "duckduckgo";
                      ALLOWED_SEARCH_ENGINES = "bing,duckduckgo,brave,startpage,baidu";
                      MCP_TOOL_FETCH_WEB_NAME = "<disabled>";
                      MCP_TOOL_FETCH_GITHUB_NAME = "<disabled>";
                      MCP_TOOL_FETCH_CSDN_NAME = "<disabled>";
                      MCP_TOOL_FETCH_JUEJIN_NAME = "<disabled>";
                      MCP_TOOL_FETCH_LINUXDO_NAME = "<disabled>";
                    };
                  };
                  chromium = {
                    command = "playwright-mcp";
                    args = [
                      "--headless"
                      "--isolated"
                      "--no-webmcp"
                      "--sandbox"
                      "--output-dir"
                      "/tmp/alyosha-playwright"
                    ];
                    tools = [
                      "browser_navigate"
                      "browser_navigate_back"
                      "browser_snapshot"
                      "browser_click"
                      "browser_type"
                      "browser_fill_form"
                      "browser_press_key"
                      "browser_select_option"
                      "browser_wait_for"
                    ];
                  };
                };
              };
            };
          }
          ./hosts/ms02/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "before-home-manager";
            home-manager.users.mjli = import ./home/linux.nix;
          }
        ];
      };

      darwinConfigurations.macbook = nix-darwin.lib.darwinSystem {
        specialArgs = {
          llmAgents = llm-agents;
        };
        modules = [
          ./hosts/macbook/configuration.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "before-home-manager";
            home-manager.users.snuffred = import ./home/darwin.nix;
          }
        ];
      };
    };
}
