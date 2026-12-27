{ lib, pkgs, ... }:
{
  system.stateVersion = "26.05";
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.trusted-users = [
    "root"
    "@wheel"
  ];
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      cursor = {
        size = 24;
        theme = "capitaine-cursors";
      };
      keyboard = {
        layout = "us";
      };
    };

  };

  environment.systemPackages = with pkgs; [
    tuigreet
    pavucontrol
    playerctl
  ];

  # Sound
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Bluetooth
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = false;

  time.timeZone = "Europe/Istanbul";
  i18n.defaultLocale = "en_GB.UTF-8";
  networking = {
    networkmanager.enable = true;
  };
  programs.nm-applet.enable = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nix.optimise = {
    automatic = true;
    persistent = true;
    dates = [ "Mon 03:45" ];
  };
  nix.settings.auto-optimise-store = true;

  fonts.fontconfig = {
    enable = true;
    hinting.enable = true;
    antialias = true;
  };
}
