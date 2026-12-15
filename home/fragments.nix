{ pkgs, ... }:

{
  home.packages = [ pkgs.fragments ];

  dconf.settings."de/haeckerfelix/Fragments" = {
    enable-notifications-downloaded = true;
    enable-notifications-new-torrent = true;
    trash-original-torrent-files = false;
    inhibit-suspend-active-torrents = true;
    remote-access = false;

    # window-width = 900;
    # window-height = 700;
    # client-last-connection = "00000000-0000-0000-0000-000000000000";
  };

  xdg.mimeApps.defaultApplications = {
    "application/x-bittorrent" = "de.haeckerfelix.Fragments.desktop";
    "x-scheme-handler/magnet" = "de.haeckerfelix.Fragments.desktop";
  };
}
