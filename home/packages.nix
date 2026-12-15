{ pkgs, ... }:

{
  home.packages =
    with pkgs;
    [
      ffmpeg
      p7zip
      poppler
      resvg
      imagemagick
      exiftool
      mediainfo
      gapless
      loupe
      showtime
      jq
      fd
      fzf
      zoxide
      eza
      wl-clipboard
      age
      compsize
      gnome-disk-utility
      nautilus
      localsend
      anki
      openscad

      mufradat
      music-manager
    ]
    ++ [
      pkgs.unstable.claude-agent-acp
      pkgs.unstable.claude-code
      pkgs.unstable.errands
      pkgs.unstable.solidcraft
      pkgs.unstable.yt-dlp
    ];
}
