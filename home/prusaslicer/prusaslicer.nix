{ lib, pkgs, ... }:

let
  # PrusaSlicer stores a G-code block on one line with a literal \n between
  # lines. This lets the profiles hold it as a normal multi-line string.
  gcode = s: lib.replaceStrings [ "\n" ] [ "\\n" ] (lib.removeSuffix "\n" s);

  profiles = {
    print = import ./print.nix;
    printer = import ./printer.nix { inherit gcode; };
  };

  # A profile file is `key = value`, one per line, keys sorted. The file name
  # is the preset name.
  ini =
    attrs:
    "# managed by Nix, see home/prusaslicer/\n"
    + lib.generators.toKeyValue { mkKeyValue = k: v: "${k} = ${v}"; } attrs;

  presets =
    kind:
    lib.mapAttrs' (
      name: attrs: lib.nameValuePair "PrusaSlicer/${kind}/${name}.ini" { text = ini attrs; }
    ) profiles.${kind};

  spoolman-sync = pkgs.writeShellApplication {
    name = "spoolman-sync";
    runtimeInputs = [
      pkgs.curl
      pkgs.jq
    ];
    runtimeEnv.MATERIALS_JSON = pkgs.writeText "materials.json" (
      builtins.toJSON (import ./materials.nix)
    );
    text = builtins.readFile ./spoolman-sync.sh;
  };

  # Syncs the filament presets just before PrusaSlicer reads them. If Spoolman
  # is down, the presets from the last sync are used.
  prusa-slicer = pkgs.symlinkJoin {
    name = "prusa-slicer-synced";
    paths = [ pkgs.prusa-slicer ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/prusa-slicer --run "${lib.getExe spoolman-sync} || true"
    '';
  };
in
{
  home.packages = [
    prusa-slicer
    spoolman-sync
  ];

  # One entry per file, so print/ and printer/ stay real directories.
  xdg.configFile = presets "print" // presets "printer";
}
