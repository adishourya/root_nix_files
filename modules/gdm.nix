# The login screen: GDM (no GNOME desktop installed; only its login screen). It came back on
# 2026-12-05 in place of COSMIC's greeter. Its background is the workation picture, like the boot screen.
{ pkgs, ... }:

let
  # GDM's background is a rule in GNOME Shell's built-in theme (#lockDialogGroup, plain #222226).
  # GNOME Shell reads its theme from GNOME_SHELL_DATADIR when set, so GDM gets a copy of that
  # folder with the rule pointing at assets/workation/workation.png, the same picture as the
  # boot screen (modules/boot). Nothing is recompiled; the copy follows gnome-shell on every update.
  wallpaper = ../assets/workation/workation.png;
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
      grep -q 'workation.png' $work/org/gnome/shell/theme/gnome-shell-dark.css \
        || { echo "the #lockDialogGroup rule wasn't found: GNOME Shell's theme changed" >&2; exit 1; }

      echo "<gresources><gresource prefix=\"/org/gnome/shell/theme\">$files</gresource></gresources>" > $work/theme.xml
      glib-compile-resources --sourcedir=$work/org/gnome/shell/theme \
        --target=$out/gnome-shell-theme.gresource $work/theme.xml
    '';
in
{
  services.displayManager.gdm.enable = true;
  # unlock the login keyring (saved passwords) with the login password
  security.pam.services.gdm-password.enableGnomeKeyring = true;
  # GDM's GNOME Shell reads this through /etc/pam/environment; nothing else uses it
  environment.sessionVariables.GNOME_SHELL_DATADIR = "${gdmShellData}";
}
