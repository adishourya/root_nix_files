# The desktop: COSMIC (System76), with GDM as the login screen. GNOME was removed on 2026-12-04;
# GDM came back as the login screen on 2026-12-05 (in place of cosmic-greeter).
# The COSMIC module brings its apps (Files, Terminal, Edit, Settings, Store, ...), the keyring,
# file portals, NetworkManager, UPower and Bluetooth; this file adds the rest.
{ pkgs, rune-applets-src, ... }:

let
  # my panel applets (~/code/cosmic-applets-rune): workspace dots in place of COSMIC's numbers
  runeApplets = pkgs.callPackage "${rune-applets-src}/package.nix" { };

  # GDM's background is a rule in GNOME Shell's built-in theme (#lockDialogGroup, plain #222226).
  # GNOME Shell reads its theme from GNOME_SHELL_DATADIR when set, so GDM gets a copy of that
  # folder with the rule pointing at assets/login-wallpaper.jpeg (the COSMIC wallpaper as of
  # 2026-12-05). Nothing is recompiled; the copy follows gnome-shell on every update.
  wallpaper = ../assets/login-wallpaper.jpeg;
  gdmShellData = pkgs.runCommand "gnome-shell-data-gdm-wallpaper"
    { nativeBuildInputs = [ pkgs.glib pkgs.perl ]; } ''
      shell=${pkgs.gnome-shell}/share/gnome-shell
      cp -r --no-preserve=mode $shell $out
      theme=$shell/gnome-shell-theme.gresource

      work=$(mktemp -d)
      files=""
      for r in $(gresource list $theme); do
        mkdir -p "$work$(dirname $r)"
        gresource extract $theme $r > "$work$r"
        files="$files<file>''${r#/org/gnome/shell/theme/}</file>"
      done
      for css in $work/org/gnome/shell/theme/*.css; do
        perl -0pi -e 's|#lockDialogGroup \{\s*background-color: [^;]+; \}|#lockDialogGroup {\n  background: #222226 url("file://${wallpaper}");\n  background-size: cover;\n  background-position: center; }|' $css
      done
      grep -q 'login-wallpaper' $work/org/gnome/shell/theme/gnome-shell-dark.css \
        || { echo "the #lockDialogGroup rule wasn't found: GNOME Shell's theme changed" >&2; exit 1; }

      echo "<gresources><gresource prefix=\"/org/gnome/shell/theme\">$files</gresource></gresources>" > $work/theme.xml
      glib-compile-resources --sourcedir=$work/org/gnome/shell/theme \
        --target=$out/gnome-shell-theme.gresource $work/theme.xml
    '';
in
{
  services.desktopManager.cosmic.enable = true;
  # system-wide, where cosmic-panel finds applets' .desktop files; placed in the panel by
  # ~/.config/cosmic/com.system76.CosmicPanel.Panel/v1/plugins_wings
  environment.systemPackages = [ runeApplets ];

  services.displayManager.gdm.enable = true;
  # unlock the login keyring (saved passwords) with the login password
  security.pam.services.gdm-password.enableGnomeKeyring = true;
  # GDM's GNOME Shell reads this through /etc/pam/environment; nothing else uses it
  environment.sessionVariables.GNOME_SHELL_DATADIR = "${gdmShellData}";

  # keyboard layout (COSMIC reads XKB's rules from here too)
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # power modes in COSMIC's battery menu; drives the Lenovo platform profile (Fn+Q follows it)
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  services.printing.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  hardware.enableRedistributableFirmware = true; # includes sof-firmware

  hardware.bluetooth.enable = true;

  programs.firefox.enable = true;

  services.flatpak.enable = true;

  fonts.packages = with pkgs; [
    inter
    martian-mono
    noto-fonts
    noto-fonts-color-emoji
    material-symbols
  ];
}
