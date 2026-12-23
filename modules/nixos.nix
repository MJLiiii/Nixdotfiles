# System-level settings for every NixOS host. Hosts import this file.
{ inputs, pkgs, ... }:
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    ./common.nix
  ];

  nix.gc.dates = "weekly";

  # Server administration and hardware tools, available to root as well.
  # Development tools are per-user: see home/packages.nix.
  environment.systemPackages = with pkgs; [
    curl
    wget
    htop
    btop
    rsync
    jq
    cowsay
    pciutils
    usbutils
    ethtool
    smartmontools
    fastfetch
    docker-compose
    nodejs_24 # Remote Desktop Commander, below
  ];

  # Containers and virtual machines.
  virtualisation.docker.enable = true;
  virtualisation.libvirtd.enable = true;

  # PostgreSQL 18, available only on localhost.
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_18;
    settings.listen_addresses = "localhost";
  };

  # Compatibility for VS Code Remote-SSH, browsers, and Python extensions:
  # libraries for downloaded browser binaries and Python extensions.
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc
    zlib
    glib
    gtk3
    gdk-pixbuf
    nss
    nspr
    dbus
    dbus-glib
    at-spi2-core
    pango
    cairo
    fontconfig
    freetype
    alsa-lib
    libGL
    libdrm
    libxkbcommon
    wayland
    libX11
    libXext
    libXrender
    libXrandr
    libXcomposite
    libXdamage
    libXfixes
    libXcursor
    libXi
    libXt
    libXtst
    libxcb
  ];

  # Graphics libraries/drivers and fonts for browser rendering.
  hardware.graphics.enable = true;
  fonts.packages = with pkgs; [
    dejavu_fonts
    maple-mono.NF-CN-unhinted
  ];

  # Remote Desktop Commander.
  # Pair once as mjli before enabling this service. The agent reuses
  # credentials saved under /home/mjli/.desktop-commander-device/.
  systemd.services.desktop-commander = {
    description = "Remote Desktop Commander";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    startLimitIntervalSec = 0;

    path = [
      pkgs.nodejs_24
      pkgs.bash
      pkgs.coreutils
    ];
    environment.HOME = "/home/mjli";

    serviceConfig = {
      Type = "simple";
      User = "mjli";
      WorkingDirectory = "/home/mjli";
      Restart = "always";
      RestartSec = "15s";
      TimeoutStopSec = "30s";
    };

    # Include installed system/user tools for commands run by the agent.
    # @latest is resolved by npm at startup, independently of flake.lock.
    script = ''
      export PATH="/run/wrappers/bin:/run/current-system/sw/bin:/etc/profiles/per-user/mjli/bin:/home/mjli/.nix-profile/bin:$PATH"
      exec ${pkgs.nodejs_24}/bin/npx --yes @wonderwhy-er/desktop-commander@latest remote
    '';
  };
}
