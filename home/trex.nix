# trex, my terminal (~/code/trex, flake input trex): the program, its icon and its entry in the app
# launcher. Its keys are in dotfiles/hypr/binds.lua and labwc/rc.xml; its settings are its own
# (~/.config/trex/config), and its sessions live in Rex (rex.nix).
{ pkgs, inputs, ... }:

let
  unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  trex = pkgs.callPackage "${inputs.trex}/package.nix" {
    rustPlatform = pkgs.makeRustPlatform { inherit (unstable) rustc cargo; };
  };
in
{
  home.packages = [ trex ];
}
