# PostgreSQL 18 for local development, replacing Homebrew's postgresql@18.
# Runs as a launchd user agent; the socket stays in /tmp on macOS. initdb's
# last -U wins, so the superuser is snuffred (as under Homebrew) and peer/trust
# logins keep working without passwords.
{ lib, pkgs, ... }:
{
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
