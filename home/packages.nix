{ pkgs, ... }:

let
  # nixpkgs' uv wrapper defaults UV_SYSTEM_CERTS=1, which aborts in the build
  # sandbox (SSL_CERT_FILE=/no-cert-file.crt) even with UV_OFFLINE=1
  anki-no-system-certs = pkgs.anki.overrideAttrs (old: {
    env = old.env // { UV_SYSTEM_CERTS = "0"; };
  });

  # errands reaches urllib3-future through caldav and niquests. The nixpkgs
  # build of urllib3-future fails three of its own tests, which stops the whole
  # build, and the test suites of the three are slow, so none of them run
  errands-no-tests = pkgs.errands.override {
    python3Packages = pkgs.python3Packages.overrideScope (_: prev: {
      urllib3-future = prev.urllib3-future.overridePythonAttrs { doCheck = false; };
      niquests = prev.niquests.overridePythonAttrs { doCheck = false; };
      caldav = prev.caldav.overridePythonAttrs { doCheck = false; };
    });
  };
in
{
  home.packages = with pkgs; [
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
    errands-no-tests
    localsend
    anki-no-system-certs
    prusa-slicer
    openscad

    mufradat
    music-manager
  ] ++ [
    pkgs.unstable.claude-agent-acp
    pkgs.unstable.claude-code
    pkgs.unstable.solidcraft
    pkgs.unstable.yt-dlp
  ];
}