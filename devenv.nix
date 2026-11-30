{
  pkgs,
  ...
}:

{
  packages = [ pkgs.nixfmt ];
  env.IN_DEVENV_SHELL = "devenv nix";
  languages.nix.enable = true;
}
