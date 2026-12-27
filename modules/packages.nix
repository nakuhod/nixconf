{ pkgs, ... }:
{
  programs.thunar.enable = true;
  services.gvfs.enable = true; # Mount, trash, and other functionalities
  services.tumbler.enable = true; # Thumbnail support for images

  services.mullvad-vpn = {
    enable = true;
    enableEarlyBootBlocking = false;
    gui = {
      enable = true;
    };
  };

  programs.wireshark = with pkgs; {
    enable = true;
    package = wireshark;
    dumpcap.enable = true;
  };

  environment.systemPackages = with pkgs; [
    awww
    blanket
    clock-rs
    firefox
    gimp
    halloy
    kdePackages.kclock
    kdePackages.okular
    monero-gui
    mpv
    nsxiv
    obs-studio
    openvpn
    ungoogled-chromium
    (emacsWithPackagesFromUsePackage {
      package = pkgs.emacs;
      config = ../dotfiles/emacs/config.el;
      alwaysEnsure = true;
      defaultInitFile = true;
      alwaysTangle = false;
    })
  ];
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
    nerd-fonts.iosevka
    nerd-fonts.caskaydia-mono
    nerd-fonts.fira-code
    terminus_font_ttf
  ];
}
