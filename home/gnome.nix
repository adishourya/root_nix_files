# GNOME keyboard shortcuts and window behaviour, modelled on the Hyprland binds
# (~/code/hyprland-rune/hypr/binds.lua). Super is the modifier throughout.
#
# Every shortcut GNOME has is listed here: the ones below get keys, all others are off,
# so Super+1 can't open a dock app again and a fresh install comes out the same.
# home-manager writes these on every `rebuild`; a change made in GNOME Settings lasts
# only until then, so make changes here.
#
# Key names: <Super> <Shift> <Control> <Alt>, then a key (x, Return, Print, F7, comma).
# To find what a key is called: `wev` or `xev`, or set it once in Settings and run
# `dconf dump /org/gnome/desktop/wm/keybindings/`.
{ config, lib, ... }:

let
  gv = lib.hm.gvariant;
  off = gv.mkEmptyArray gv.type.string;
  allOff = keys: lib.genAttrs keys (_: off);

  # Super+1 .. Super+9, Super+0 → workspaces 1 .. 10
  digit = n: toString (lib.mod n 10);
  workspaces = lib.listToAttrs (lib.concatMap (n: [
    { name = "switch-to-workspace-${toString n}"; value = [ "<Super>${digit n}" ]; }
    { name = "move-to-workspace-${toString n}"; value = [ "<Super><Shift>${digit n}" ]; }
  ]) (lib.range 1 10));

  runeterm = "env -u WAYLAND_DISPLAY ${config.home.homeDirectory}/.local/bin/runeterm";
in
{
  dconf.settings = {
    # ---- windows -----------------------------------------------------------
    "org/gnome/desktop/wm/keybindings" = allOff [
      "activate-window-menu" "always-on-top" "begin-move" "begin-resize" "close"
      "cycle-group" "cycle-group-backward" "cycle-panels" "cycle-panels-backward"
      "cycle-windows" "cycle-windows-backward" "lower" "maximize" "maximize-horizontally"
      "maximize-vertically" "minimize" "move-to-center" "move-to-corner-ne" "move-to-corner-nw"
      "move-to-corner-se" "move-to-corner-sw" "move-to-monitor-down" "move-to-monitor-left"
      "move-to-monitor-right" "move-to-monitor-up" "move-to-side-e" "move-to-side-n"
      "move-to-side-s" "move-to-side-w" "move-to-workspace-11" "move-to-workspace-12"
      "move-to-workspace-down" "move-to-workspace-last" "move-to-workspace-left"
      "move-to-workspace-right" "move-to-workspace-up" "panel-main-menu" "panel-run-dialog"
      "raise" "raise-or-lower" "set-spew-mark" "show-desktop" "switch-applications"
      "switch-applications-backward" "switch-group" "switch-group-backward" "switch-panels"
      "switch-panels-backward" "switch-to-workspace-11" "switch-to-workspace-12"
      "switch-to-workspace-down" "switch-to-workspace-last" "switch-to-workspace-left"
      "switch-to-workspace-right" "switch-to-workspace-up" "switch-windows"
      "switch-windows-backward" "toggle-above" "toggle-fullscreen" "toggle-maximized"
      "toggle-on-all-workspaces" "unmaximize"
    ] // workspaces // {
      close             = [ "<Super>x" ];
      toggle-fullscreen = [ "<Super>f" ];
      toggle-maximized  = [ "<Super><Shift>f" ];
      maximize          = [ "<Super><Shift>k" ];
      unmaximize        = [ "<Super><Shift>j" ];
      minimize          = [ "<Super>m" ];
      # focus the next / previous window (GNOME has no "focus left/right")
      cycle-windows          = [ "<Super>l" ];
      cycle-windows-backward = [ "<Super>h" ];
      # move or resize with the arrow keys (or the mouse), Return or Escape to finish
      begin-move   = [ "<Super><Alt>m" ];
      begin-resize = [ "<Super><Alt>r" ];
      move-to-monitor-left  = [ "<Super><Control><Shift>h" ];
      move-to-monitor-right = [ "<Super><Control><Shift>l" ];
      switch-input-source          = [ "XF86Keyboard" ];
      switch-input-source-backward = [ "<Shift>XF86Keyboard" ];
    };

    # half-screen tiling: Super+Shift+H / L, like moving a window left / right in Hyprland
    "org/gnome/mutter/keybindings" = allOff [ "cancel-input-capture" "rotate-monitor" ] // {
      toggle-tiled-left  = [ "<Super><Shift>h" ];
      toggle-tiled-right = [ "<Super><Shift>l" ];
      switch-monitor     = [ "XF86Display" ];
    };

    # Super alone: overview and search. Super+drag moves a window, Super+right-drag resizes:
    # that's how a window without a title bar (runeterm) gets moved with the mouse.
    "org/gnome/mutter" = {
      overlay-key = "Super";
      dynamic-workspaces = false; # ten fixed workspaces, one per Super+digit
      workspaces-only-on-primary = false;
    };
    "org/gnome/desktop/wm/preferences" = {
      num-workspaces = 10;
      mouse-button-modifier = "<Super>";
      resize-with-right-button = true;
    };

    # ---- shell -------------------------------------------------------------
    "org/gnome/shell/keybindings" = allOff [
      "focus-active-notification" "shift-overview-down" "shift-overview-up"
      "show-screen-recording-ui" "toggle-overview" "toggle-quick-settings"
      "screen-brightness-cycle" "screen-brightness-cycle-monitor"
      "open-new-window-application-1" "open-new-window-application-2" "open-new-window-application-3"
      "open-new-window-application-4" "open-new-window-application-5" "open-new-window-application-6"
      "open-new-window-application-7" "open-new-window-application-8" "open-new-window-application-9"
      "switch-to-application-1" "switch-to-application-2" "switch-to-application-3"
      "switch-to-application-4" "switch-to-application-5" "switch-to-application-6"
      "switch-to-application-7" "switch-to-application-8" "switch-to-application-9"
    ] // {
      toggle-application-view = [ "<Super>a" ];
      toggle-message-tray     = [ "<Super>n" ];
      show-screenshot-ui      = [ "Print" "<Super><Shift>p" ];   # region, window or screen
      screenshot              = [ "<Control>Print" ];             # whole screen at once
      screenshot-window       = [ "<Alt>Print" ];
      # the laptop's brightness keys
      screen-brightness-up           = [ "XF86MonBrightnessUp" ];
      screen-brightness-down         = [ "XF86MonBrightnessDown" ];
      screen-brightness-up-monitor   = [ "<Shift>XF86MonBrightnessUp" ];
      screen-brightness-down-monitor = [ "<Shift>XF86MonBrightnessDown" ];
    };

    # ---- launchers and hardware keys -----------------------------------------
    "org/gnome/settings-daemon/plugins/media-keys" = allOff [
      "battery-status" "calculator" "control-center" "decrease-text-size" "eject" "email"
      "help" "hibernate" "home" "increase-text-size" "keyboard-brightness-down"
      "keyboard-brightness-toggle" "keyboard-brightness-up" "magnifier" "magnifier-zoom-in"
      "magnifier-zoom-out" "media" "mic-mute" "next" "on-screen-keyboard" "pause" "play"
      "playback-forward" "playback-random" "playback-repeat" "playback-rewind" "power"
      "previous" "reboot" "rfkill" "rfkill-bluetooth" "rotate-video-lock" "screenreader"
      "screensaver" "search" "shutdown" "stop" "suspend" "toggle-contrast" "touchpad-off"
      "touchpad-on" "touchpad-toggle" "volume-down" "volume-down-precise" "volume-down-quiet"
      "volume-mute" "volume-mute-quiet" "volume-up" "volume-up-precise" "volume-up-quiet" "www"
    ] // {
      logout = [ "<Super><Shift>e" ];
      custom-keybindings = [ "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/runeterm/" ];

      # the dedicated keys on the keyboard (volume, media, mic, keyboard light, ...)
      volume-up-static           = [ "XF86AudioRaiseVolume" "<Ctrl>XF86AudioRaiseVolume" ];
      volume-down-static         = [ "XF86AudioLowerVolume" "<Ctrl>XF86AudioLowerVolume" ];
      volume-mute-static         = [ "XF86AudioMute" ];
      volume-up-precise-static   = [ "<Shift>XF86AudioRaiseVolume" "<Ctrl><Shift>XF86AudioRaiseVolume" ];
      volume-down-precise-static = [ "<Shift>XF86AudioLowerVolume" "<Ctrl><Shift>XF86AudioLowerVolume" ];
      volume-up-quiet-static     = [ "<Alt>XF86AudioRaiseVolume" "<Alt><Ctrl>XF86AudioRaiseVolume" ];
      volume-down-quiet-static   = [ "<Alt>XF86AudioLowerVolume" "<Alt><Ctrl>XF86AudioLowerVolume" ];
      volume-mute-quiet-static   = [ "<Alt>XF86AudioMute" ];
      mic-mute-static            = [ "XF86AudioMicMute" ];
      play-static                = [ "XF86AudioPlay" "<Ctrl>XF86AudioPlay" ];
      pause-static               = [ "XF86AudioPause" ];
      stop-static                = [ "XF86AudioStop" ];
      next-static                = [ "XF86AudioNext" "<Ctrl>XF86AudioNext" ];
      previous-static            = [ "XF86AudioPrev" "<Ctrl>XF86AudioPrev" ];
      playback-rewind-static     = [ "XF86AudioRewind" ];
      playback-forward-static    = [ "XF86AudioForward" ];
      playback-repeat-static     = [ "XF86AudioRepeat" ];
      playback-random-static     = [ "XF86AudioRandomPlay" ];
      media-static               = [ "XF86AudioMedia" ];
      keyboard-brightness-up-static     = [ "XF86KbdBrightnessUp" ];
      keyboard-brightness-down-static   = [ "XF86KbdBrightnessDown" ];
      keyboard-brightness-toggle-static = [ "XF86KbdLightOnOff" ];
      touchpad-toggle-static     = [ "XF86TouchpadToggle" "<Ctrl><Super>XF86TouchpadToggle" ];
      touchpad-on-static         = [ "XF86TouchpadOn" ];
      touchpad-off-static        = [ "XF86TouchpadOff" ];
      rfkill-static              = [ "XF86WLAN" "XF86UWB" "XF86RFKill" ];
      rfkill-bluetooth-static    = [ "XF86Bluetooth" ];
      rotate-video-lock-static   = [ "XF86RotationLockToggle" ];
      power-static               = [ "XF86PowerOff" ];
      suspend-static             = [ "XF86Sleep" ];
      hibernate-static           = [ "XF86Suspend" "XF86Hibernate" ];
      screensaver-static         = [ "XF86ScreenSaver" ];
      battery-status-static      = [ "XF86Battery" ];
      calculator-static          = [ "XF86Calculator" ];
      search-static              = [ "XF86Search" ];
      www-static                 = [ "XF86WWW" ];
      email-static               = [ "XF86Mail" ];
      home-static                = [ "XF86Explorer" ];
      control-center-static      = [ "XF86Tools" ];
      eject-static               = [ "XF86Eject" ];
    };

    # Super+Return: a terminal. Add more launchers like this one, and list each path above.
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/runeterm" = {
      name = "runeterm";
      command = runeterm;
      binding = "<Super>Return";
    };
  };
}
