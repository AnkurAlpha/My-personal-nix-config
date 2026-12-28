# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

{
  services.displayManager.sddm.theme = pkgs.lib.mkForce "sddm-astronaut-theme";
  imports =
    [
      ../../modules/identity.nix
      ./identity.nix
      ./sddm-astronaut.nix
      ./session-appearance.nix
      ../../modules/system/session-appearance.nix
    ./printing-peripherals.nix
    ../../modules/system/printing-peripherals.nix
    ./storage-filesystems.nix
    ../../modules/system/storage-filesystems.nix
    ./qt-appearance.nix
    ../../modules/system/qt-appearance-options.nix
    ./desktop-customization.nix
    ../../modules/system/desktop-customization.nix
    ./security-privacy.nix
    ../../modules/system/security-privacy.nix
      ./gaming.nix
      ./browsers.nix
    ./media.nix
    ./social.nix
      ./gpu.nix # Include the results of the hardware scan.
      ./fimloom.nix
      ./virtualization.nix
      ../../modules/system/virtualization.nix
      ./multi-host.nix
      ../../modules/system/multi-host.nix
      ./nixos-updates.nix
      ../../modules/system/nixos-updates.nix
      ./garuda-extras.nix
      ./garuda-system-goodies.nix
      ./garuda-terminal-goodies.nix
      ./performance-tuning.nix
      ../../modules/system/performance-tuning.nix
      ./power-battery.nix
      ../../modules/system/power-battery.nix
      ./btrfs-maintenance.nix
      ./hardware-configuration.nix
      ./shell-fish.nix
      ../../modules/applications/options.nix
      ../../modules/applications/docker.nix
      ./applications.nix
      ./kde-cleanup.nix
      ../../modules/system/kde-cleanup.nix
      ./networking.nix
      ../../modules/system/networking.nix
      ./audio-bluetooth.nix
      ../../modules/system/audio-bluetooth.nix
      ./maintenance.nix
      ../../modules/system/maintenance.nix
      ../../modules/hyprland.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_6_18;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Kolkata";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_IN";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.${config.my.user.name} = {
    isNormalUser = true;
    description = config.my.user.description;
    extraGroups = [ "networkmanager" "wheel" ];
    packages = [ ];  # Managed by Home Manager utilities.kate
  };

  # Install firefox.
  # programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  # User applications are managed by Home Manager under home/ankur/applications/.
  environment.systemPackages = [ ];
  # for shortcut build commands/just temporary
  programs.nh = {
    enable = true;
    flake = "${config.my.user.homeDirectory}/nixos-config";
  };
  # Application switches are in ./applications.nix.


  nix.settings.experimental-features = [
  	"nix-command"
  	"flakes"
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

# Enable Bluetooth
hardware.bluetooth = {
  enable = true;
  powerOnBoot = true;
};
fileSystems."/mnt/garuda" = {
  device = "/dev/disk/by-uuid/10d1b76f-c159-4116-896c-8c87d6aca6d9";
  fsType = "btrfs";
  options = [
    "subvolid=5"
    "nofail"
  ];
};
}
