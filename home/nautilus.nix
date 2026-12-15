{ config, lib, ... }:

let
  dirs = config.xdg.userDirs;

  sidebarFolders = [
    dirs.documents
    dirs.music
    dirs.pictures
    dirs.videos
    dirs.download
    "${config.home.homeDirectory}/Documents/uni"
    "${config.home.homeDirectory}/Documents/SolidCraft"
  ];

  uri = path: "file://" + lib.concatMapStringsSep "/" lib.escapeURL (lib.splitString "/" path);
in
{
  xdg.configFile."gtk-3.0/bookmarks".text = lib.concatMapStrings (
    path: "${uri path}\n"
  ) sidebarFolders;

  xdg.configFile."autostart/user-dirs-update-gtk.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=User folders update
    Exec=true
    Hidden=true
  '';

  dconf.settings = {
    "org/gnome/nautilus/list-view" = {
      default-column-order = [
        "name"
        "date_modified"
        "size"
        "group"
        "owner"
        "permissions"
        "type"
        "date_created"
        "date_accessed"
        "recency"
        "detailed_type"
      ];
      default-visible-columns = [
        "name"
        "date_modified"
        "size"
        "permissions"
      ];
      default-zoom-level = "small";
    };
    "org/gnome/nautilus/preferences" = {
      date-time-format = "detailed";
      default-folder-viewer = "list-view";
      migrated-gtk-settings = true;
      show-create-link = true;
      show-delete-permanently = true;
    };
  };
}
