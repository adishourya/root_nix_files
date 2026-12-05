# Boot, in the "workation" look (assets/workation: the picture and its looping video):
# - the Limine menu: the picture, dimmed, with the menu on a dark panel, in Martian Mono
# - the Plymouth splash: the video on a loop until the login screen (and at shutdown/restart)
# Pond's boot menu and splash were here until 2026-12-05.
{ pkgs, ... }:

let
  martian = "${pkgs.martian-mono}/share/fonts/truetype";
  picture = ../../assets/workation/workation.png;
  video = ../../assets/workation/workation.mp4;

  # Limine only takes 8-dot-wide CP437 bitmap fonts, so this is Martian Mono drawn into that
  # grid (limine-font.py): its letters at 14 px from the Condensed cut, which fits the 8x16
  # cell, Medium for strokes that survive at that size; box drawing and arrows (the menu's
  # tree) stay Limine's own. Shown at 2x on the 2560x1600 panel.
  limineFont = pkgs.runCommand "martian-mono-limine.f16"
    { nativeBuildInputs = [ (pkgs.python3.withPackages (p: [ p.pillow ])) ]; } ''
      tar -xf ${pkgs.limine.src} --wildcards '*/common/lib/gterm.c'
      python3 ${./limine-font.py} ${martian}/MartianMonoCondensed-Medium.ttf */common/lib/gterm.c 14 $out
    '';

  # the picture filling the 2560x1600 panel, dimmed, with a dark panel where Limine centres
  # its menu (with 5 generations) and the heading above it; previewed in QEMU at 2560x1600
  wallpaper = pkgs.runCommand "workation-limine-wallpaper.png"
    { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
      magick ${picture} -resize 2560x1600^ -gravity center -extent 2560x1600 \
        -fill '#0b0f12' -colorize 45% \
        \( -size 2560x1600 xc:none -fill 'rgba(8,11,14,0.62)' \
           -draw 'roundrectangle 430,470 2070,950 36,36' -blur 0x2 \) -composite \
        -gravity northwest \
        -font ${martian}/MartianMono-Medium.ttf -pointsize 30 -fill '#c9b9a8' \
          -annotate +500+525 'BOOT MENU' \
        -font ${martian}/MartianMono-Regular.ttf -pointsize 64 -fill '#f3ece3' \
          -annotate +500+568 'Choose what to start' \
        -strip PNG24:$out
    '';

  # The splash (workation.script): the video as 15 fps frames, cut to 16:10 like the panel at
  # 1280x800 (scaled up on screen) and reduced to 256 colours, which looks the same and keeps
  # the 80 frames to ~30 MB of initrd.
  fps = 15;
  splash = pkgs.runCommand "plymouth-theme-workation"
    { nativeBuildInputs = with pkgs; [ ffmpeg-headless pngquant imagemagick ]; } ''
      dir=$out/share/plymouth/themes/workation
      mkdir -p $dir/frames
      ffmpeg -v error -i ${video} \
        -vf 'fps=${toString fps},crop=ih*16/10:ih,scale=1280:800:flags=lanczos' \
        -start_number 0 $dir/frames/f%d.png
      pngquant --quality=70-95 --speed 3 --ext .png --force $dir/frames/*.png
      frames=$(ls $dir/frames | wc -l)
      [ "$frames" -gt 0 ]
      magick -size 16x16 xc:'#0b0f12' $dir/band.png

      substitute ${./workation.script} $dir/workation.script \
        --replace-fail @FRAMES@ $frames --replace-fail @FPS@ ${toString fps}
      cat > $dir/workation.plymouth <<EOF
      [Plymouth Theme]
      Name=Workation
      Description=The workation video on a loop
      ModuleName=script

      [script]
      ImageDir=$dir
      ScriptFile=$dir/workation.script
      Font=Martian Mono 14
      MonospaceFont=Martian Mono 14
      ConsoleLogTextColor=0xf3ece3ff
      ConsoleLogBackgroundColor=0x0b0f12ff
      EOF
    '';
in
{
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.limine = {
    enable = true;
    # each initrd is ~145 MB (NVIDIA + the splash's frames), on a 1 GB EFI partition
    maxGenerations = 5;
    additionalFiles."limine/martian-mono.f16" = limineFont;
    extraConfig = ''
      term_font: boot():/limine/martian-mono.f16
      term_font_size: 8x16
    '';
    style = {
      wallpapers = [ wallpaper ];
      wallpaperStyle = "centered";
      backdrop = "0B0F12";
      interface.branding = " ";
      interface.helpHidden = true; # arrows/enter still work
      graphicalTerminal = {
        font.scale = "2x2";
        # cream text, the selected entry inverted; the lamps' orange for highlights
        foreground = "E9DFD3";
        brightForeground = "FFB27A";
        background = "FF0B0F12"; # transparent: the wallpaper shows through
        brightBackground = "2A3238";
        palette = "14191D;D96C5B;9FC2A0;FFB27A;7FA3B5;C79BB0;8EC1C4;B8B0A6";
        brightPalette = "2A3238;E88A79;B8D8B9;FFC99E;9DBDCC;DDB6C8;A9D6D8;F3ECE3";
        margin = 0;
        marginGradient = 0;
      };
    };
  };

  boot.plymouth = {
    enable = true;
    theme = "workation";
    themePackages = [ splash ];
    font = "${martian}/MartianMono-Regular.ttf"; # the one font in the initrd, for its text
    extraConfig = "DeviceScale=1"; # the script fills each screen itself
  };

  # quiet boot: no kernel or systemd text over the splash
  boot.consoleLogLevel = 3;
  boot.kernelParams = [
    "quiet" "splash" "udev.log_level=3" "rd.udev.log_level=3"
    "systemd.show_status=false" "vt.global_cursor_default=0"
  ];

  # the screen hangs off the NVIDIA card (discrete only): load its driver in the initrd so
  # the splash shows at full resolution from the start, not after the switch to the real root
  boot.initrd.kernelModules = [ "nvidia" "nvidia_modeset" "nvidia_uvm" "nvidia_drm" ];
}
