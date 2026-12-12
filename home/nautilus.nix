{ config, lib, ... }:

let
  dirs = config.xdg.userDirs;

  # The folders in the Nautilus sidebar, top to bottom. Add an absolute path
  # (such as "${config.home.homeDirectory}/Documents/uni") to show a folder and
  # delete a line to hide it. The first five are what GNOME puts there by default.
  sidebarFolders = [
    dirs.documents
    dirs.music
    dirs.pictures
    dirs.videos
    dirs.download
    "${config.home.homeDirectory}/Documents/uni"
    "${config.home.homeDirectory}/Documents/SolidCraft"
  ];

  # percent-encode each path segment, so a space or an umlaut survives
  uri = path:
    "file://" + lib.concatMapStringsSep "/" lib.escapeURL (lib.splitString "/" path);
in
{
  # Nautilus reads the sidebar folders from this file, one URI per line
  xdg.configFile."gtk-3.0/bookmarks".text =
    lib.concatMapStrings (path: "${uri path}\n") sidebarFolders;

  # xdg-user-dirs-gtk rewrites that file at every login by replacing it, which
  # would swap the symlink for a plain file that Home Manager then refuses to
  # overwrite. A user entry of the same name with Hidden=true switches the
  # system one off; gnome-session only reads it if Type, Name and Exec are there.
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
        "name" "date_modified" "size" "group" "owner" "permissions" "type"
        "date_created" "date_accessed" "recency" "detailed_type"
      ];
      default-visible-columns = [ "name" "date_modified" "size" "permissions" ];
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