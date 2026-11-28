{
  config,
  pkgs,
  environment,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
  ];

  # Boot
  boot.loader = {
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot/efi";
    };
    timeout = 15;
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      gfxmodeEfi = "1920x1200";
      useOSProber = true;
      configurationLimit = 10;
    };
  };
  boot.plymouth.enable = true;
  boot.consoleLogLevel = 3;
  boot.initrd.verbose = false;
  boot.kernelParams = ["quiet" "rd.udev.log_level=3" "rd.systemd.show_status=auto"];

  catppuccin = {
    enable = true;
    autoEnable = true;
    cache.enable = true;
    grub.enable = true;
    grub.flavor = "mocha";
    plymouth.enable = true;
    plymouth.flavor = "mocha";
    sddm.enable = false;
  };

  # Nix
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.settings = {
    auto-optimise-store = true;
    experimental-features = ["nix-command" "flakes"];
    trusted-users = ["root" environment.user.name];
    trusted-public-keys = ["devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="];
  };

  sops = {
    defaultSopsFile = ./secrets/users.yaml;
    age.keyFile = environment.paths.sopsAgeKey;
    secrets."${environment.user.name}-password".neededForUsers = true;
    secrets.torguard-wireguard-private-key = {};
  };

  # Network
  networking.hostName = environment.host.name;
  networking.networkmanager.enable = true;
  networking.wg-quick.interfaces.torguard = let
    vpn = environment.vpn.torguard;
  in {
    autostart = false;
    address = [vpn.address];
    dns = [vpn.dns];
    inherit (vpn) mtu;
    privateKeyFile = config.sops.secrets.torguard-wireguard-private-key.path;
    peers = [
      {
        inherit (vpn) publicKey endpoint;
        allowedIPs = ["0.0.0.0/0"];
        persistentKeepalive = 25;
      }
    ];
  };
  networking.firewall.checkReversePath = "loose";
  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  # Locale
  time.timeZone = environment.locale.timeZone;
  i18n.defaultLocale = environment.locale.defaultLocale;
  console.keyMap = environment.locale.keyMap;

  # Desktop
  services.xserver.enable = true;
  services.xserver.xkb.layout = environment.locale.keyMap;
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm.enable = true;

  nixpkgs.config.allowUnfree = true; # required for NVIDIA driver

  # Auth
  security.pam.services.sddm.enableKwallet = true;

  # Sound
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true; # required for PipeWire's realtime scheduling

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Users
  users.users.${environment.user.name} = {
    isNormalUser = true;
    extraGroups = ["wheel" "networkmanager"]; # wheel = sudo access
    hashedPasswordFile = config.sops.secrets."${environment.user.name}-password".path;
    shell = pkgs.zsh;
  };

  # Programs
  programs.firefox.enable = true;
  programs.ssh.startAgent = true;
  programs.ssh.systemd-ssh-proxy.enable = false;
  programs.zsh.enable = true;
  programs.nix-ld.enable = true;

  system.stateVersion = "26.05"; # never change
}
