# ms02: gwscli, Google's command line for Gmail, Calendar and Drive, for Zosima.
# The sign-in is not here. It is in ~/.config/gwscli, made by `gwscli auth login`.
{ pkgs, ... }:
let
  # Version 1.0.24. Google has only one address, always with the newest version,
  # so a new version makes this hash wrong. To update, change both.
  program = pkgs.fetchurl {
    name = "gwscli-1.0.24";
    url = "https://dl.google.com/workspace-cli/linux/gwscli";
    hash = "sha256-TGLp60J+xwopONe57dsF0qBxM2SxxlCvbzWwnQ/xQ24=";
    executable = true;
  };
in
{
  environment.systemPackages = [
    (pkgs.writeShellScriptBin "gwscli" ''
      export GWSCLI_TELEMETRY_ENABLED=0
      exec ${program} "$@"
    '')
  ];
}
