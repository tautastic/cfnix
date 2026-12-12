{ pkgs, ... }:

let
  # vibe-rs is a passthru derivation, so its tests must be disabled separately
  mistral-vibe-no-tests = pkgs.unstable.mistral-vibe.overrideAttrs (old: {
    doCheck = false;
    doInstallCheck = false;
    passthru = old.passthru // {
      # aws-lc: cargoSetupHook forces the system AWS-LC, which nixpkgs-unstable
      # does not give vibe-rs yet (fixed on nixpkgs master)
      vibe-rs = old.passthru.vibe-rs.overrideAttrs (rs: {
        doCheck = false;
        buildInputs = rs.buildInputs ++ [ pkgs.unstable.aws-lc ];
      });
    };
  });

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

    compsize

    gnome-disk-utility
    nautilus
    errands-no-tests

    anki-no-system-certs
    localsend

    age

    mufradat
    music-manager

    mistral-vibe-no-tests

    prusa-slicer
    openscad
  ] ++ [
    pkgs.unstable.claude-agent-acp
    pkgs.unstable.claude-code
    pkgs.unstable.solidcraft
    pkgs.unstable.yt-dlp
  ];
}