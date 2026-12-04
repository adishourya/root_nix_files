# Boot splash: the nixos-artwork "binary-black" wallpaper, full screen, from the kernel
# handing over until the login screen. The menu before it (systemd-boot) stays text.
{ config, pkgs, ... }:

let
  # assets/boot-splash.png: nix-wallpaper-binary-black.png (4096², from ~/Pictures/nixos-artwork),
  # centre cropped to 16:10 and scaled to the panel's 2560x1600
  theme = pkgs.runCommand "plymouth-binary-black" { } ''
    dir=$out/share/plymouth/themes/binary-black
    mkdir -p $dir
    cp ${../assets/boot-splash.png} $dir/splash.png
    cat > $dir/binary-black.plymouth <<EOF
    [Plymouth Theme]
    Name=binary-black
    Description=NixOS binary-black wallpaper
    ModuleName=script

    [script]
    ImageDir=$dir
    ScriptFile=$dir/binary-black.script
    EOF
    cat > $dir/binary-black.script <<'EOF'
    # cover the screen (crop, never stretch), centred, on the wallpaper's own black
    Window.SetBackgroundTopColor(0.039, 0.039, 0.039);
    Window.SetBackgroundBottomColor(0.039, 0.039, 0.039);

    image = Image("splash.png");
    sw = Window.GetWidth();
    sh = Window.GetHeight();
    scale = Math.Max(sw / image.GetWidth(), sh / image.GetHeight());
    image = image.Scale(image.GetWidth() * scale, image.GetHeight() * scale);
    splash = Sprite(image);
    splash.SetX(Window.GetX() + (sw - image.GetWidth()) / 2);
    splash.SetY(Window.GetY() + (sh - image.GetHeight()) / 2);
    splash.SetZ(-10);

    # a password prompt, should a disk ever ask for one
    prompt = Sprite();
    fun display_password(text, bullets) {
      s = text + "  ";
      for (i = 0; i < bullets; i++) s += "•";
      prompt.SetImage(Image.Text(s, 0.85, 0.85, 0.85));
      prompt.SetX(Window.GetX() + (sw - prompt.GetImage().GetWidth()) / 2);
      prompt.SetY(Window.GetY() + sh * 0.75);
      prompt.SetOpacity(1);
    }
    fun display_normal() { prompt.SetOpacity(0); }
    Plymouth.SetDisplayPasswordFunction(display_password);
    Plymouth.SetDisplayNormalFunction(display_normal);
    EOF
  '';
in
{
  boot.plymouth = {
    enable = true;
    theme = "binary-black";
    themePackages = [ theme ];
  };

  # quiet boot: no kernel or systemd text over the splash
  boot.kernelParams = [ "quiet" "splash" "udev.log_level=3" "systemd.show_status=auto" ];
  boot.consoleLogLevel = 3;

  # the screen hangs off the NVIDIA card (discrete only): load its driver in the initrd so
  # the splash shows at full resolution from the start, not after the switch to the real root
  boot.initrd.kernelModules = [ "nvidia" "nvidia_modeset" "nvidia_uvm" "nvidia_drm" ];

  # NVIDIA in the initrd makes each one far bigger, and systemd-boot keeps one per
  # generation on the 1 GB EFI partition: keep the menu to the last 5 (about 113 MB each, against 28 MB before)
  boot.loader.systemd-boot.configurationLimit = 5;
}
