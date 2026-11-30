{ pkgs, ... }:
{
  programs.niri = {
    enable = true;
  };
  security.pam.services.login.fprintAuth = false;

  environment.systemPackages = with pkgs; [
    noctalia
    nwg-look
    adw-gtk3
    capitaine-cursors
    papirus-icon-theme
    xwayland-satellite
  ];

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [ xdg-desktop-portal-gtk ];
  };

}
