# ms02: nightly backup to a folder on the same disk, with restic.
#
# This brings back deleted or changed files and databases. It does not help if
# the disk itself fails. Only root can read or change the backup folder.
{ pkgs, ... }:
{
  services.restic.backups.ms02 = {
    repository = "/var/backup/restic";
    # restic requires a password. It adds no protection here, because the backup
    # sits next to the original files, so it is not a secret.
    passwordFile = "${pkgs.writeText "restic-password" "ms02"}";
    initialize = true;

    paths = [
      "/home/mjli"
      "/srv"
      "/var/backup/postgresql"
    ];

    # Only things that can be downloaded or built again.
    exclude = [
      "/home/mjli/.cache"
      "/home/mjli/.cargo/registry"
      "/home/mjli/.claude/remote/ccd-cli"
      "/home/mjli/.codex/packages"
      "/home/mjli/.elan"
      "/home/mjli/.local/share/claude/versions"
      "/home/mjli/.rustup"
      "/home/mjli/.vscode-server"
      ".lake"
      ".venv"
      "node_modules"
    ];
    extraBackupArgs = [
      "--exclude-caches" # Folders marked CACHEDIR.TAG, such as Cargo's target.
      "--one-file-system"
    ];

    pruneOpts = [
      "--keep-daily 7"
      "--keep-weekly 4"
      "--keep-monthly 12"
    ];

    timerConfig = {
      OnCalendar = "03:00";
      RandomizedDelaySec = "30m";
      Persistent = true; # Catch up after a night when ms02 was off.
    };
  };

  # Dump every database just before each backup. If the dump fails, the files
  # are still backed up, and postgresqlBackup.service shows the failure.
  services.postgresqlBackup = {
    enable = true;
    backupAll = true;
    compression = "none"; # restic compresses, and finds unchanged data better.
    startAt = [ ];
  };

  systemd.services.restic-backups-ms02 = {
    wants = [ "postgresqlBackup.service" ];
    after = [ "postgresqlBackup.service" ];
  };

  systemd.tmpfiles.rules = [ "d /var/backup/restic 0700 root root - -" ];
}
