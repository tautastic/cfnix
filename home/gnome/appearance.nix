{ lib, ... }:

{
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      enable-hot-corners = false;
      clock-format = "24h";
      clock-show-weekday = true;
      clock-show-date = true;
    };

    "org/gnome/desktop/privacy" = {
      disable-camera = true;
      remember-recent-files = false;
      remove-old-trash-files = true;
      remove-old-temp-files = true;
      old-files-age = lib.hm.gvariant.mkUint32 1;
    };
    "org/gnome/desktop/notifications".show-in-lock-screen = false;
    "org/gnome/desktop/location".enabled = false;
    "org/gnome/desktop/screen-time-limits".history-enabled = false;
    "org/gnome/desktop/search-providers".disable-external = true;
    "org/gnome/desktop/datetime".automatic-timezone = false;

    "org/gnome/mutter" = {
      edge-tiling = true;
      dynamic-workspaces = false;
      workspaces-only-on-primary = true;
    };
    "org/gnome/desktop/wm/preferences".num-workspaces = 4;
    "org/gnome/shell/app-switcher".current-workspace-only = false;

    "org/gnome/desktop/peripherals/mouse" = {
      left-handed = false;
      accel-profile = "flat";
      speed = -0.15;
      natural-scroll = false;
    };

    "org/gtk/settings/file-chooser".clock-format = "24h";
    "org/gtk/gtk4/settings/file-chooser" = {
      show-hidden = true;
      sort-directories-first = true;
    };
  };
}
