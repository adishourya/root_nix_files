# COSMIC desktop, next to GNOME (modules/desktop.nix), which stays the stable fallback.
# GDM remains the login screen: pick "COSMIC" or "GNOME" from its session menu (gear icon)
# before logging in. To remove COSMIC, drop this module's import in
# hosts/lenovoLaptop/configuration.nix and rebuild.
{ ... }:

{
  services.desktopManager.cosmic.enable = true;
}
