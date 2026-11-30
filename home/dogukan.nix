{
  config,
  pkgs,
  hostname,
  ...
}:
let
  repo_name = "nixconf";
  dotfiles = "${config.home.homeDirectory}/${repo_name}/dotfiles";
  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
  configs = {
    foot = "foot";
    ghostty = "ghostty";
    hypr = "hypr";
    niri = "niri";
    noctalia = "noctalia";
    nvim = "nvim";
    xfce4 = "xfce4";
  };
in
{
  imports = [
    ../modules/home-manager/librewolf.nix
  ];
  home.username = "dogukan";
  home.homeDirectory = "/home/dogukan";
  home.stateVersion = "26.05";

  programs.foot.enable = true;
  programs.neovim.defaultEditor = true;

  programs.tmux = {
    enable = true;
    plugins = [ pkgs.tmuxPlugins.resurrect ];
    extraConfig = ''
      source-file "${dotfiles}/tmux/config.conf"
    '';
  };

  xdg.configFile = builtins.mapAttrs (name: subpath: {
    source = create_symlink "${dotfiles}/${subpath}/";
    recursive = true;
  }) configs;

  home.packages = with pkgs; [
    kitty
    gcc
    gnumake
    neovim
    tree-sitter
    ripgrep
  ];

}
