# Prism (github.com/Hellcat5011/prism), a Rust Wayland shell for MangoWM. Upstream ships an Arch
# package and an installer into ~/.local; this is the same layout in the store, after its
# deploy/arch/PKGBUILD. Prism finds its scripts and data at <binary>/../share/prism, so nothing
# needs patching. Left out: prism-secretd and the PAM keyring module (Prism's own keyring).
{
  lib,
  rustPlatform,
  src,
  pkg-config,
  wrapGAppsHook3,
  wayland,
  libxkbcommon,
  cairo,
  pango,
  gdk-pixbuf,
  gtk3,
  glib,
  gsettings-desktop-schemas,
  pam,
  ffmpeg,
  pipewire,
  # programs it runs (docs/INSTALL.md's table, checked against the Command::new calls)
  wireplumber,
  xdg-utils,
  fontconfig,
  matugen,
  networkmanager,
  bluez,
  upower,
  curl,
  pulseaudio,
  brightnessctl,
  ddcutil,
  wtype,
  tesseract,
  python3,
  mango,
  systemd,
  procps,
  libsecret,
  gnome-online-accounts-gtk,
}:

rustPlatform.buildRustPackage {
  pname = "prism";
  version = "0.3.2";
  inherit src;

  cargoLock.lockFile = "${src}/Cargo.lock";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook # libclang, for the FFmpeg and PipeWire bindings
    wrapGAppsHook3
  ];
  buildInputs = [
    wayland
    libxkbcommon
    cairo
    pango
    gdk-pixbuf
    gtk3
    glib
    gsettings-desktop-schemas # gsettings: following the icon theme
    pam
    ffmpeg
    pipewire
  ];

  # the keyring tests start their own D-Bus daemons
  doCheck = false;

  # Prism looks for things at Arch's /usr paths; on NixOS they are elsewhere:
  # - services (its dependency check, and whether online calendars are on): their D-Bus files
  #   are under /run/current-system/sw; obexd is in bluez itself (NixOS links no libexec)
  # - GOA's sign-in dialog for Google/Microsoft, which it would otherwise offer to pacman-install
  # - time zones for calendar events, and systemd-run (apps launched in their own scope)
  postPatch = ''
    substituteInPlace crates/prism-common/src/deps.rs \
      --replace-fail '"/usr/libexec/bluetooth/obexd"' '"${bluez}/libexec/bluetooth/obexd"' \
      --replace-fail /usr/share/dbus-1 /run/current-system/sw/share/dbus-1 \
      --replace-fail '"/usr/bin/' '"/run/current-system/sw/bin/' \
      --replace-fail /usr/libexec/ /run/current-system/sw/libexec/ \
      --replace-fail '"/usr/lib/xdg-desktop-portal"' '"/run/current-system/sw/share/xdg-desktop-portal/portals"'
    substituteInPlace crates/prism-common/src/eds.rs crates/prism-ui/src/settings_accounts.rs \
      --replace-fail /usr/share/dbus-1 /run/current-system/sw/share/dbus-1
    substituteInPlace crates/prism-ui/src/settings_accounts.rs \
      --replace-fail '"/usr/bin/gnome-online-accounts-gtk"' '"${gnome-online-accounts-gtk}/bin/gnome-online-accounts-gtk"'
    substituteInPlace crates/prism-common/src/calendar.rs \
      --replace-fail '"/usr/share/zoneinfo"' '"/etc/zoneinfo"'
    substituteInPlace crates/prism-common/src/apps.rs \
      --replace-fail '"/usr/bin/systemd-run"' '"/run/current-system/sw/bin/systemd-run"'
  '';

  postInstall = ''
    # Prism's own keyring stays off: gnome-keyring keeps the passwords
    rm -f $out/bin/prism-secretd $out/lib/libpam_prism_keyring.so

    share=$out/share/prism
    install -dm755 $share/scripts $share/data
    install -m644 scripts/*.py $share/scripts/
    install -m755 scripts/*.sh $share/scripts/
    cp -r data/. $share/data/
    cp -r --no-preserve=mode deploy $share/deploy
    install -Dm644 assets/wallpapers/prism.png $share/wallpapers/prism.png

    install -Dm644 assets/logo/prism-app.svg $out/share/icons/hicolor/scalable/apps/prism.svg
    install -Dm644 deploy/prism-settings.desktop $out/share/applications/prism-settings.desktop
    install -Dm644 man/prism-ctl.1 $out/share/man/man1/prism-ctl.1
    install -Dm644 -t $out/share/fonts/prism deploy/fonts/*.ttf
  '';

  preFixup = ''
    gappsWrapperArgs+=(--prefix PATH : ${lib.makeBinPath [
      wireplumber
      pipewire
      xdg-utils
      glib
      fontconfig
      matugen
      networkmanager
      bluez
      upower
      ffmpeg
      curl
      pulseaudio
      brightnessctl
      ddcutil
      wtype
      tesseract
      python3
      mango
      systemd
      procps
      libsecret
    ]})
  '';

  meta = {
    description = "Native Rust Wayland desktop shell for MangoWM";
    homepage = "https://github.com/Hellcat5011/prism";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    mainProgram = "prism-ctl";
  };
}
