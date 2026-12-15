{ config, lib, ... }:

{
  dconf.settings."com/github/neithern/g4music" = {
    music-dir = "file://${config.home.homeDirectory}/Music/Library";
    monitor-changes = true;
    replay-gain = lib.hm.gvariant.mkUint32 1;
    rotate-cover = false;
    show-peak = false;
  };

  xdg.mimeApps.defaultApplications = {
    "audio/mpeg" = "com.github.neithern.g4music.desktop";
    "audio/x-mpegurl" = "com.github.neithern.g4music.desktop";
  };
}
