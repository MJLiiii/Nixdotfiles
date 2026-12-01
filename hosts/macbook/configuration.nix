# Machine-specific nix-darwin settings for Apple Silicon macOS.
{
  lib,
  pkgs,
  llmAgents,
  ...
}:
let
  agents = llmAgents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  nixpkgs.hostPlatform = "aarch64-darwin";

  system.primaryUser = "snuffred";
  system.stateVersion = 6;

  users.users.snuffred = {
    name = "snuffred";
    home = "/Users/snuffred";
  };

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };
    gc = {
      automatic = true;
      interval = {
        Weekday = 0;
        Hour = 3;
        Minute = 0;
      };
      options = "--delete-older-than 30d";
    };
    optimise.automatic = true;
  };

  programs.zsh.enable = true;

  environment.systemPackages =
    (with pkgs; [
      git
      vim
      nixfmt
      nixd
    ])
    ++ [
      # Coding agents from Numtide, updated faster than Nixpkgs.
      agents.claude-code
      agents.codex
      agents.opencode
      agents.antigravity-cli
    ];

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    maple-mono.NF-CN-unhinted
  ];

  # PostgreSQL 18 for local development, replacing Homebrew's postgresql@18.
  # Runs as a launchd user agent; the socket stays in /tmp on macOS. initdb's
  # last -U wins, so the superuser is snuffred (as under Homebrew) and peer/trust
  # logins keep working without passwords.
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_18;
    dataDir = "/Users/snuffred/.local/share/postgresql/18";
    initdbArgs = [
      "-U"
      "snuffred"
      "--encoding=UTF8"
      "--locale=en_US.UTF-8"
    ];
    # Local-only development server: trust, like Homebrew's default cluster.
    authentication = lib.mkForce ''
      local all all              trust
      host  all all 127.0.0.1/32 trust
      host  all all ::1/128      trust
    '';
    settings = {
      timezone = "Europe/Amsterdam";
      log_timezone = "Europe/Amsterdam";
      datestyle = "iso, mdy";
      lc_messages = "en_US.UTF-8";
      lc_monetary = "en_US.UTF-8";
      lc_numeric = "en_US.UTF-8";
      lc_time = "en_US.UTF-8";
      default_text_search_config = "pg_catalog.english";
    };
  };

  # GUI apps stay in Homebrew but are declared here. Command-line tools come
  # from Nix (home/darwin.nix and above).
  # cleanup = "none" leaves undeclared Homebrew packages alone; switch to
  # "uninstall" once this list is complete to make it the single source of truth.
  homebrew = {
    enable = true;
    onActivation.cleanup = "none";
    taps = [
      "nikitabobko/tap"
      "darrylmorley/whatcable"
    ];
    # No formulae: every command-line tool comes from Nix.
    brews = [ ];
    casks = [
      "nikitabobko/tap/aerospace"
      "darrylmorley/whatcable/whatcable"
      "antigravity"
      "antigravity-ide"
      "betterdisplay"
      "chatgpt"
      "claude"
      "clion"
      "dash@6"
      "discord"
      "displaylink"
      "downie"
      "ghostty"
      "google-chrome"
      "google-drive"
      "istat-menus"
      "latest"
      "localsend"
      "mactex"
      "miktex-console"
      "mos"
      "movist-pro"
      "notion"
      "obsidian"
      "opencode-desktop"
      "orbstack"
      "pearcleaner"
      "qspace-pro"
      "qt-creator"
      "slack"
      "spotify"
      "telegram"
      "visual-studio-code"
      "zed"
      "zoom"
      "zotero"
      "zulip"
    ];
  };
}
