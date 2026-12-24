# ms02: the NixOS development server.
# Only machine identity, hardware, networking and the user live here; shared
# behaviour is in modules/nixos.nix (system) and home/ (user).
{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  # This file contains public keys only.
  sshKeys = builtins.filter (line: line != "" && !(lib.hasPrefix "#" line)) (
    lib.splitString "\n" (builtins.readFile ./authorized_keys)
  );
in
{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.rex.nixosModules.default
    ./backup.nix
    ./hardware-configuration.nix
    ./disko.nix
    ./gwscli.nix
    ./zosima.nix
    ../../modules/nixos.nix
  ];

  home-manager.users.mjli = import ../../home;

  assertions = [
    {
      assertion = sshKeys != [ ];
      message = "Populate authorized_keys with your SSH PUBLIC key before installation.";
    }
  ];

  # Host settings
  networking.hostName = "ms02";
  time.timeZone = "Europe/Amsterdam";
  i18n.defaultLocale = "en_US.UTF-8";

  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 20;
    };
    efi.canTouchEfiVariables = true;
  };

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  services.fstrim.enable = true;

  # Match the actual in-use Intel I226-V NIC by MAC, not interface name.
  networking.useDHCP = false;
  systemd.network.enable = true;
  services.resolved.enable = true; # Use DNS servers learned via DHCP/RA.
  systemd.network.networks."10-wired" = {
    matchConfig.MACAddress = "38:05:25:36:31:70";
    networkConfig = {
      DHCP = "ipv4";
      IPv6AcceptRA = true;
    };
  };

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 22 ];
  };

  environment.sessionVariables = {
    COLORTERM = "truecolor";
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AcceptEnv = [
        "COLORTERM"
        "TERM"
      ];
    };
  };

  services.rex.enable = true;

  users.users.mjli = {
    isNormalUser = true;
    uid = 1000;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "docker"
      "libvirtd"
    ];
    openssh.authorizedKeys.keys = sshKeys;
    linger = true; # Start user services without an interactive login.
  };

  # Key-only SSH access; wheel can administer without a local password.
  # Review this choice before putting the server on an untrusted network.
  security.sudo.wheelNeedsPassword = false;

  systemd.tmpfiles.rules = [
    "d /srv/agents 0750 mjli users - -"
    "d /srv/containers 0750 mjli users - -"
    "d /srv/vms 0750 mjli users - -"
  ];

  # Keep the release used at first installation.
  system.stateVersion = "26.05";
}
