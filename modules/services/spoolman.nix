{ ... }:

{
  services.spoolman.enable = true;

  nixpkgs.overlays = [ (final: _: { spoolman = final.unstable.spoolman; }) ];
}
