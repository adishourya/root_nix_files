# Pond (Butterfly's desktop: their Quickshell shell on niri, github.com/bflycomputer/pond-interface),
# from the pond-nix flake input. A second session next to COSMIC: pick "niri" at the login screen.
# Pond's boot splash is on too; its boot menu style is copied onto Limine in modules/boot.nix.
{ ... }:

{
  pond.enable = true;
  pond.users = [ "adi" ]; # video, i2c (external monitor brightness), uinput (vicinae typing)

  pond.interface.displayManager.enable = false; # cosmic-greeter stays the login screen
  pond.grub.enable = false; # boot menu is Limine, styled like Pond's GRUB theme (boot.nix)
  pond.gtk.enable = false; # COSMIC themes GTK apps itself
  # CachyOS-style tuning (oomd, sysctls, DNS via resolved, an extra NVIDIA option): left out so
  # the NVIDIA sleep setup and networking stay as they are
  pond.optimizations.enable = false;

  # vicinae (Pond's launcher, Super+Space) runs as a daemon from every graphical session:
  # only start it in niri, not under COSMIC, which has spotlight
  systemd.user.services.vicinae.unitConfig.ConditionEnvironment = "XDG_CURRENT_DESKTOP=niri";

  # niri on NVIDIA: the driver's free-buffer pool makes compositors hold ~1 GB of VRAM;
  # this application profile is the fix niri's wiki gives
  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".text =
    builtins.toJSON {
      rules = [
        {
          pattern = { feature = "procname"; matches = "niri"; };
          profile = "Limit Free Buffer Pool On Wayland Compositors";
        }
      ];
      profiles = [
        {
          name = "Limit Free Buffer Pool On Wayland Compositors";
          settings = [ { key = "GLVidHeapReuseRatio"; value = 0; } ];
        }
      ];
    };
}
