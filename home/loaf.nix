# loaf: terminal file manager, from its own flake (the `loaf` input in flake.nix)
{ inputs, pkgs, ... }:
{
  home.packages = [
    inputs.loaf.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
