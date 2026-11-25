{ pkgs, ... }:
let
  gproxy = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "gproxy";
    version = "4.2.5";
    src = pkgs.fetchurl {
      url = "https://github.com/LeenHawk/gproxy/releases/download/v${version}/gproxy-headless-linux-x86_64-musl.zip";
      hash = "sha256-lnRvOGElOHWHtU9OOcskYMheqmEDywEsE935OBskNiE=";
    };
    nativeBuildInputs = [ pkgs.unzip ];
    sourceRoot = ".";
    dontConfigure = true;
    dontBuild = true;
    dontFixup = true;
    installPhase = "install -Dm755 gproxy $out/bin/gproxy";
    meta.platforms = [ "x86_64-linux" ];
  };
in
{
  systemd.services.gproxy = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    unitConfig.ConditionPathExists = "/home/mjli/.config/alyosha/gproxy.env";
    serviceConfig = {
      User = "mjli";
      EnvironmentFile = "/home/mjli/.config/alyosha/gproxy.env";
      WorkingDirectory = "/home/mjli/.local/share/alyosha/gproxy";
      ExecStart = "${gproxy}/bin/gproxy serve --host 127.0.0.1 --port 18787 --data-dir /home/mjli/.local/share/alyosha/gproxy --log-format json --log-filter info --update-automatic=false";
      Restart = "on-failure";
    };
  };
}
