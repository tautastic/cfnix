{ ... }:

{
  # Listens on 127.0.0.1 only, because the firewall is off. The database is in
  # /var/lib/spoolman.
  services.spoolman.enable = true;

  # Spoolman 0.23.1 passes `method=` to starlette's FileResponse, which starlette
  # 1.x no longer accepts, so every JS and CSS file answers 500 and the web UI
  # stays blank. Starlette reads the method from the request itself. The service
  # runs the copy of the sources in runpath/, so that is the file to patch. Once
  # nixpkgs fixes the package the pattern is gone and this fails to build, which
  # is the signal to delete the overlay.
  nixpkgs.overlays = [
    (_: prev: {
      spoolman = prev.spoolman.overrideAttrs (old: {
        postInstall = old.postInstall + ''
          substituteInPlace $out/runpath/spoolman/client.py --replace-fail ", method=method" ""
        '';
      });
    })
  ];
}
