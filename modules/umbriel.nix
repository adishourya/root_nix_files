# Umbriel, a wlroots compositor (github:noctalia-dev/umbriel, flake input umbriel), as a second
# session next to COSMIC: pick it at the GDM login. Added 2026-12-05. Its config is
# home/dotfiles/umbriel/config.toml (linked in home/dotfiles.nix): keybinds from hyprland-rune,
# Clia Openbox title bars. The bar is pleamar (home/dotfiles/pleamar); Noctalia was tried and
# dropped the same day.
{ inputs, pkgs, ... }:

let
  pleamar = inputs.pleamar.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [ inputs.umbriel.nixosModules.default ];

  # installs it, registers the session and sets up xdg-desktop-portal-umbriel
  programs.umbriel.enable = true;

  # the project's prebuilt binaries (that's why the input does not follow our nixpkgs)
  nix.settings = {
    substituters = [ "https://noctalia.cachix.org" ];
    trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
  };

  environment.systemPackages = with pkgs; [
    # pleamar, the bar: started by Umbriel's autostart (config.toml), so it stays out of COSMIC;
    # not its home-manager module, whose autostart runs in every session.
    pleamar
    # for the screenshot binds (home/dotfiles/umbriel/scripts)
    grim slurp wl-clipboard libnotify
  ];
}
