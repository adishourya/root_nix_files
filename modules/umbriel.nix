# Umbriel, a wlroots compositor (github:noctalia-dev/umbriel, flake input umbriel), as a second
# session next to COSMIC: pick it at the GDM login. Added 2026-12-05. Its config is
# home/dotfiles/umbriel/config.toml (linked in home/dotfiles.nix): keybinds from hyprland-rune,
# Clia Openbox title bars.
{ inputs, pkgs, ... }:

{
  imports = [
    inputs.umbriel.nixosModules.default
    inputs.noctalia.nixosModules.default
  ];

  # installs it, registers the session and sets up xdg-desktop-portal-umbriel
  programs.umbriel.enable = true;

  # Noctalia shell: bar, notifications, OSD. Started by Umbriel's autostart (config.toml), not a
  # systemd service, so it stays out of COSMIC. NetworkManager, Bluetooth, UPower and power
  # profiles are already on (desktop.nix, network.nix), so no recommendedServices.
  programs.noctalia.enable = true;

  # the project's prebuilt binaries (that's why the input does not follow our nixpkgs)
  nix.settings = {
    substituters = [ "https://noctalia.cachix.org" ];
    trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
  };

  # for the screenshot binds (home/dotfiles/umbriel/scripts)
  environment.systemPackages = with pkgs; [ grim slurp wl-clipboard libnotify ];
}
