{ config, pkgs, ... }:

let
  lmstudio-nix = builtins.fetchTarball "https://github.com/Daaboulex/lmstudio-nix/archive/main.tar.gz";
    pkgs-unstable = import <nixpkgs-unstable> {
    config.allowUnfree = true;
  };
in
{
  imports =
    [
      # Include the results of the hardware scan.
      ./hardware-configurations/desktop.nix
      ./modules/common.nix
      ./modules/desktop.nix
      ./modules/user.nix
      ./modules/headless.nix
      "${lmstudio-nix}/nixos-module.nix"
    ];

  fileSystems."/".options = [ "noatime" "nodiratime" "discard" ];

  boot = {
    plymouth = {
      enable = true;
      theme = "spinner";
    };

    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
    ];
    loader.timeout = 0;
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  nixpkgs.config.nvidia.acceptLicense = true;

  networking = {
    useDHCP = false;
    defaultGateway = "10.0.0.1";
    interfaces.wlp8s0.ipv4.addresses = [
      { address = "10.0.0.7"; prefixLength = 24; }
    ];
    hostName = "codebreaker"; # Define your hostname.

    hosts = {
      "10.0.0.5" = [ "radicale.spaceheaterlab.net" ];
      "10.0.0.6" = [ "lab.cyberhawks.org" ];
      "10.0.0.7" = [ "ai.spaceheaterlab.net" ];
    };

    firewall = {
      enable = true;
      trustedInterfaces = [ config.services.tailscale.interfaceName ];
      allowedUDPPorts = [ config.services.tailscale.port ];
    };
  };

  services.tailscale = {
    useRoutingFeatures = "server";
    extraSetFlags = [
      "--advertise-routes=10.1.0.0/24"
    ];
  };

  services.syncthing.openDefaultPorts = true;


  nixpkgs.config.cudaSupport = false;
  nix.settings = {
    extra-substituters = [
      "https://cache.flox.dev"
    ];
    extra-trusted-public-keys = [
      "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs="
    ];
  };


  hardware.hackrf.enable = true;

  # This is intentionally workstation-only: the Corsair DIMMs are connected
  # through this machine's AMD SMBus.  Load its driver so OpenRGB can find the
  # RAM reliably.
  services.hardware.openrgb = {
    enable = true;
    motherboard = "amd";
  };

  # The OpenRGB daemon starts before it has finished detecting controllers.
  # Wait for that scan, then explicitly put every Vengeance DIMM into Direct
  # mode and set every LED to black (off).  Selecting the controller prevents
  # this from changing lighting on unrelated devices.
  systemd.services.openrgb-ram-off = {
    description = "Turn off Corsair Vengeance RAM RGB";
    wantedBy = [ "multi-user.target" ];
    requires = [ "openrgb.service" ];
    after = [ "openrgb.service" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStartPre = "${pkgs.coreutils}/bin/sleep 5";
    };
    script = ''
      ${pkgs.openrgb}/bin/openrgb --device Vengeance --mode direct --color 000000
    '';
  };

  services.openssh = {
    enable = true;
    ports = [ 22 ];
    openFirewall = true;
    hostKeys = [
      {
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
        type = "mldsa44-ed25519";
      }
    ];
    settings = {
      HostKeyAlgorithms = "ssh-mldsa44-ed25519";
      KbdInteractiveAuthentication = false;
      KexAlgorithms = [
        "mlkem768nistp256-sha256"
        "mlkem768x25519-sha256"
        "sntrup761x25519-sha512"
        "sntrup761x25519-sha512@openssh.com"
      ];
      PasswordAuthentication = false;
      PermitRootLogin = "no";
      #PubkeyAcceptedAlgorithms = "ssh-mldsa44-ed25519";
    };
  };

  services.fail2ban = {
    enable = true;
    maxretry = 10;
  };

  virtualisation.spiceUSBRedirection.enable = true;
  users.extraGroups.vboxusers.members = [ "me" ];

  #services.teamviewer.enable = false;

  environment.systemPackages = with pkgs; [

    (pkgs-unstable.llama-cpp.override {
      cudaSupport = true;
    })
    opencode
    nodejs

    teamviewer
    clamtk

    (lmstudio.overrideAttrs (finalAttrs: _: {
      version = "0.4.31-1";
      src = fetchurl {
        url = "https://installers.lmstudio.ai/linux/x64/${finalAttrs.version}/LM-Studio-${finalAttrs.version}-x64.AppImage";
        hash = "sha256-Dov7eO1sDRkP/rhXQR0Jr4Bm8ofZHP8EN8hrdBqUbvs=";
      };
    }))
    pkgs-unstable.llama-cpp

    exiftool

    liquidctl

    python311Packages.capstone
    python311Packages.pefile
    python311Packages.pycryptodome
    python311Packages.yara-python

    libbs2b
    libebur128
    libsndfile
    tbb

  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?

}
