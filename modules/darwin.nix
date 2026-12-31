# System-level settings for every nix-darwin host. Hosts import this file.
{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    ./common.nix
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

  # GUI apps stay in Homebrew but are declared here. Command-line tools come
  # from Nix (home/packages.nix).
  # This list is the single source of truth: cleanup = "uninstall" removes any
  # Homebrew cask or formula not declared here on every rebuild (app settings in
  # ~/Library are kept). Add apps here instead of running `brew install`.
  homebrew = {
    enable = true;
    onActivation = {
      cleanup = "uninstall";
      # Every rebuild refreshes Homebrew and upgrades outdated casks. Apps
      # with their own updater (Chrome, VS Code, Slack...) are skipped and
      # keep updating themselves; set greedyCasks = true to force them too.
      autoUpdate = true;
      upgrade = true;
    };
    taps = [
      "nikitabobko/tap"
      "darrylmorley/whatcable"
      {
        name = "mjliiii/thinglet";
        clone_target = "https://github.com/MJLiiii/Thinglet";
      }
    ];
    # No formulae: every command-line tool comes from Nix.
    brews = [ ];
    casks = [
      "nikitabobko/tap/aerospace"
      "darrylmorley/whatcable/whatcable"
      "mjliiii/thinglet/thinglet"
      "antigravity"
      "antigravity-ide"
      "betterdisplay"
      "chatgpt"
      "claude"
      "claude-duet"
      "clion"
      "dash@6"
      "discord"
      "displaylink"
      "downie"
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
      "microsoft-teams"
    ];
  };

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
}
