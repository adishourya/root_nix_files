# Boot: a Limine menu dressed in Pond's boot-menu artwork, then Pond's boot splash until the
# login screen. Both come from Pond's interface repo (flake input pond-interface);
# nothing else of Pond is installed.
{ pkgs, inputs, ... }:

let
  pond-src = inputs.pond-interface;
  # Pond's GRUB theme (pond-interface/grub) as one Limine wallpaper: plum background, the
  # peony bottom left, "Boot Menu / Choose what to start" above the menu. Limine centres its
  # menu, so the heading sits centred above it. Drawn at 2x for the 2560x1600 panel, with
  # Limine's font scaled 2x to match; a smaller screen crops it from the centre.
  art = "${pond-src}/grub/assets";
  wallpaper = pkgs.runCommand "pond-limine-wallpaper.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
    magick -size 2560x1600 xc:'#1c0919' \
      \( ${art}/12/flower.png -resize 200% \) -gravity southwest -geometry +0+0 -composite \
      \( ${art}/21/label.png -resize 200% \) -gravity north -geometry -96+440 -composite \
      \( ${art}/21/heading.png -resize 200% \) -gravity north -geometry +0+480 -composite \
      -strip PNG24:$out
  '';

  # Pond's animated splash (pond-interface/plymouth), its /usr paths pointed at the store;
  # the same recipe pond-nix uses
  splash = pkgs.runCommand "plymouth-theme-pond" { } ''
    dir=$out/share/plymouth/themes/pond
    mkdir -p $dir
    cp -r ${pond-src}/plymouth/. $dir/
    chmod -R u+w $dir
    substituteInPlace $dir/pond.plymouth \
      --replace-fail /usr/share/plymouth/themes/pond $dir
  '';
in
{
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.limine = {
    enable = true;
    # each initrd is ~113 MB with NVIDIA in it, on a 1 GB EFI partition
    maxGenerations = 5;
    style = {
      wallpapers = [ wallpaper ];
      wallpaperStyle = "centered";
      backdrop = "1C0919";
      interface.branding = " ";
      interface.helpHidden = true; # arrows/enter still work; Pond shows no key hints either
      graphicalTerminal = {
        font.scale = "2x2";
        # Pond's colours: plum ground, lavender items (the selected one inverted), lime accents
        foreground = "9C7FB4";
        brightForeground = "CBE25B";
        background = "FF1C0919"; # transparent: the wallpaper shows through
        brightBackground = "3A2440";
        palette = "1C0919;D06A6A;CBE25B;CBE25B;745888;A784C4;8FA8D0;745888";
        brightPalette = "3A2440;E08A8A;CBE25B;E5F28F;9C7FB4;C4A8DC;B0C4E0;CBE25B";
        margin = 0;
        marginGradient = 0;
      };
    };
  };

  boot.plymouth = {
    enable = true;
    theme = "pond";
    themePackages = [ splash ];
    extraConfig = "DeviceScale=1"; # Pond's script scales itself to the screen
  };

  # quiet boot: no kernel or systemd text over the splash (Pond's kernel command line)
  boot.consoleLogLevel = 3;
  boot.kernelParams = [
    "quiet" "splash" "udev.log_level=3" "rd.udev.log_level=3"
    "systemd.show_status=false" "vt.global_cursor_default=0"
  ];

  # the screen hangs off the NVIDIA card (discrete only): load its driver in the initrd so
  # the splash shows at full resolution from the start, not after the switch to the real root
  boot.initrd.kernelModules = [ "nvidia" "nvidia_modeset" "nvidia_uvm" "nvidia_drm" ];
}
