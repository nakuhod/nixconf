{ lib, pkgs, ... }:
let
  shell_scripts = import ./submodules/shell_scripts.nix { inherit pkgs; };
in
{
  # just another nixos quirk
  environment.shellAliases = {
    l = null;
    ll = null;
    ls = null;
  };
  environment.variables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    TERMINAL = "footclient";
    BROWSER = "librewolf";
    MANPAGER = "nvim +Man!";
  };

  programs.git.enable = true;

  environment.etc.".bashrc_global".source = ../dotfiles/bash/.bashrc;
  programs.bash = {
    enable = true;
    enableLsColors = false;
    promptInit = "";
    interactiveShellInit = ''
      . /etc/.bashrc_global
    '';
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      MaxAuthTries = 3;
      PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
    };
  };

  documentation = {
    dev.enable = true;
    man.cache.enable = true;
    nixos.includeAllModules = false;
  };

  environment.systemPackages = with pkgs; [
    bat
    btop
    cliphist
    curl
    devenv
    eza
    fastfetch
    fd
    fzf
    jq
    libnotify
    man-pages
    netcat-gnu
    nmap
    python3
    shell_scripts.tms
    shell_scripts.tmux-resurrect-pwd
    tealdeer
    texliveFull
    unzip
    vim
    wget
    wl-clipboard
    zip
    zoxide
  ];
}
