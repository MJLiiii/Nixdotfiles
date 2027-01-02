# ms02: the Zosima agent (github.com/MJLiiii/Zosima) and what it needs.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  zosima = inputs.zosima.packages.${pkgs.stdenv.hostPlatform.system}.default;
  uid = toString config.users.users.mjli.uid;
  zosimaEnv = {
    # The chats where you reach it. All are equal.
    ZOSIMA_PLATFORMS = "discord,telegram";
    # The next one goes on when one does not work. /model changes it in a chat.
    ZOSIMA_MODEL = "gemini-4-neon,gemini-helium,deepseek-flash";
    # Context windows in tokens (default, then model-prefix overrides).
    ZOSIMA_CONTEXT = "1000000,deepseek=128000";
  };
in
{
  environment.systemPackages = [
    zosima
    # Its browser. agent-browser finds Chromium by itself.
    pkgs.agent-browser
    pkgs.chromium
  ];

  # Share these settings with interactive `zosima run` sessions.
  environment.sessionVariables = zosimaEnv;

  # The agent on Discord and Telegram. It runs as mjli with full access, like a terminal.
  systemd.services.zosima = {
    description = "Zosima, a general agent on Discord and Telegram";
    wantedBy = [ "multi-user.target" ];
    wants = [
      "network-online.target"
      "user@${uid}.service"
    ];
    after = [
      "network-online.target"
      "postgresql.service"
      "cliproxyapi.service"
      "user@${uid}.service"
    ];
    # It starts after the token of one bot is saved.
    unitConfig.ConditionPathExists = [
      "|/home/mjli/.config/zosima/discord-token"
      "|/home/mjli/.config/zosima/telegram-token"
    ];
    startLimitIntervalSec = 0; # Never give up: it is a way into this machine.
    environment = zosimaEnv // {
      PATH = lib.mkForce "/run/wrappers/bin:/etc/profiles/per-user/mjli/bin:/run/current-system/sw/bin";
      XDG_RUNTIME_DIR = "/run/user/${uid}";
    };
    serviceConfig = {
      User = "mjli";
      WorkingDirectory = "~";
      NotifyAccess = "main"; # It reports "Ready", which `zosima switch` checks.
      ExecStart = "${lib.getExe zosima} serve";
      Restart = "always";
      RestartSec = 5;
      MemoryMax = "1G"; # Only the service. Its commands have their own units.
      OOMScoreAdjust = -500;
    };
  };

  # All commands of all its tasks together. One command may use half of the memory.
  systemd.user.slices.zosima.sliceConfig.MemoryMax = "70%";

  # Zosima's own background maintenance expires inactive command logs and
  # sandbox directories after 14 days and received attachments after
  # 30 days, while protecting active tasks, worktrees, and stop/rollback state.

  # Access to the models. It keeps the sign-ins in /var/lib/cliproxyapi and is
  # reachable only from this machine, with the key below.
  services.cliproxyapi = {
    enable = true;
    settings = {
      server.host = "127.0.0.1";
      access.api-keys = [ { _secret = "/home/mjli/.config/zosima/gateway-key"; } ];
      # DeepSeek, with an API key. It speaks the same format as Codex.
      api-keys.codex = [
        {
          name = "deepseek";
          base-url = "https://api.deepseek.com";
          keys = [ { api-key._secret = "/home/mjli/.config/zosima/deepseek-key"; } ];
          models =
            map
              (name: {
                inherit name;
                alias = name;
                is-compat = true; # Send its reasoning back, which it requires.
              })
              [
                "deepseek-v4-pro"
                "deepseek-flash"
              ];
        }
      ];
      # Do not download a web page for managing it.
      management.disable-control-panel = true;
      # Do not pretend to be OpenAI's own Codex program.
      upstream.codex.disable-codex-cloaking = true;
      # Do not add an image generation tool to every request.
      multimedia.disable-image-generation = "passthrough";
      # Zosima retries failed requests itself.
      routing.retry.request-retry = 0;
      routing.cooldown.transient-error-cooldown-seconds = -1;
    };
  };

  systemd.services.cliproxyapi.serviceConfig.OOMScoreAdjust = -500;

  # The history. Zosima writes it as the database user "zosima". Plain `psql
  # zosima` uses the user "mjli", which may only read.
  services.postgresql = {
    ensureDatabases = [ "zosima" ];
    ensureUsers = [
      {
        name = "zosima";
        ensureDBOwnership = true;
      }
      { name = "mjli"; }
    ];
    authentication = "local zosima zosima peer map=zosima";
    identMap = "zosima mjli zosima";
  };
}
