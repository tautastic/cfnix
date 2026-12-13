# Technical notes

How the parts of this configuration work, and why they are the way they are.

## Private values

`.gitattributes` marks `local/settings.nix` and `local/ssh.conf` with
`filter=redact`; everything `redact` does to files is scoped to those, which is
why this document can quote a token without being rewritten. Both files are
**tracked**, and what is committed is the tokenised form:

```nix
username = "REDACTED[SYS_USER]";
```

`redact hydrate` rewrites the tokens in place with the real values from
`.redact/secrets.age`, and git's clean filter turns every stored value back into
its token whenever git reads the file. So the working tree holds the real values
(which is what Nix evaluates), `git status` is clean, `git add -A` can only stage
the tokenised form, and GitHub only ever sees tokens.

Nix's git fetcher reads tracked files from the working tree, so the flake is
referenced as plain `.#nixos` with no `path:` prefix and `.git` is not copied
into the store. Nix caches evaluations by commit, not by content, so
`redact.postHydrate` in `home/git/git.nix` clears the cache after every hydrate.

| command | when |
|---|---|
| `redact hydrate` | after a clone or pull changed a value; the post-checkout and post-merge hooks run it |
| `redact set NAME` | store a value, from stdin or a hidden prompt; redacted files are rehydrated |
| `redact edit NAME` | change a value in `$EDITOR`; rehydrates on save |
| `redact add PATH…` | mark a file as redacted and stage it tokenised |
| `redact list` | names, where they are used, and which have no value |
| `redact status` | check the identity, store, recipients, filter, hooks and files |
| `redact check [--staged\|--history]` | scan for a value that should have been tokenised |

Two rules follow from the scheme:

- A new file has to be `git add`ed before Nix can see it; untracked files are
  invisible to the git fetcher.
- To change the *shape* of a private file (a third git identity, say), store the
  new value with `redact set NAME` first, then edit the real file and `git add`
  it. A value that is not stored has nothing to be replaced by.

`local/ssh.conf` is read verbatim into `/etc/ssh/ssh_config` by
`modules/services/openssh.nix`. Its only content is the token
`REDACTED[SSH_EXTRA_CONFIG]`, so ssh hosts are added with
`redact edit SSH_EXTRA_CONFIG` and a rebuild.

### The scanner

`redact check` searches for every stored value and every retired one (a value
replaced by `redact set` stays on the deny list), plus structural secrets: private
keys, age identities, password hashes, SCRAM verifiers, API tokens, home
directories, email addresses, public IPs and UUIDs. The default run scans the
working tree as it would be committed; `--staged` scans the index and `--history`
every blob reachable from any ref. `redact init` installs `--staged` as the
pre-commit hook, which fails closed when `redact` is not on `PATH`. A false
positive is allowed with a regular expression in `.redact/allow`, or a path is
excluded with `-redact-scan` in `.gitattributes` (as for `flake.nix` and `flake.lock`).

Documentation therefore never spells out a home directory or the username; write
`~` instead.

## Disk

`hosts/nixos/disk.nix` declares the layout with
[disko](https://github.com/nix-community/disko): GPT, a 2560 MiB ESP, and the
rest a LUKS container holding btrfs with `@`, `@home` and `@swap` subvolumes. disko
generates `fileSystems` and `boot.initrd.luks.devices`, so the disk is described
once, there is no generated `hardware-configuration.nix`, and no UUID is in the
repo. Devices are named by GPT partition label (`disk-main-ESP`,
`disk-main-luks`); filesystem labels would be unsafe because this ESP is labelled
`BOOT`, and so is every Linux installer USB stick.

**Compression.** `@` and `@home` are mounted `compress=zstd` (level 3). `@swap` is
left uncompressed: a btrfs swapfile is `NOCOW`, which btrfs never compresses.
Compression happens at write time, so the option only affects data written after
it took effect. To compress what is already there, once (it rewrites extents and
unshares reflinked or snapshot-shared data; this machine has no snapshots):

```sh
sudo btrfs filesystem defragment -r -czstd /
sudo btrfs filesystem defragment -r -czstd /home
compsize /home
```

**Swap.** 16 GiB, matching RAM so hibernation stays possible later, in its own
`@swap` subvolume so snapshotting `@` stays possible too. NixOS creates the file
itself with `btrfs filesystem mkswapfile`, which sets `NOCOW`. Two guards sit on
that unit: `RequiresMountsFor=/swap` (automatic), and
`ConditionPathIsMountPoint=/swap` in `hosts/nixos/hardware.nix`, so a missing
subvolume skips the unit instead of writing a 16 GiB file into the root. The
mount is `nofail`, so a missing subvolume cannot drop the boot into emergency
mode. Hibernation is deliberately not configured: `resume_offset` is a
machine-specific number that would have to be committed.

## Toolchains

`toolchains.nix` is the one registry (`c go hs js lean ocaml py zig`). Each entry
has `packages = p: [...]`, and optionally `icon`, `color`, `ides` and `env`. Four things are
generated from it:

- **Dev shells.** `devShells.<lang>` in `flake.nix`, built with `mkShell` (so gcc,
  make and patch are in every one), exporting the entry's `env` and
  `DEV_TOOLCHAIN=<lang>`, `DEV_TOOLCHAIN_ICON=<icon>` and
  `DEV_TOOLCHAIN_COLOR=<color>`. The right prompt shows the icon, in that colour,
  through the `toolchain` segment in `home/zsh/p10k.zsh`, which replaces
  p10k's `nix_shell` segment (it would print `impure`); the name is printed only
  for an entry without an icon, and any other nix shell, such as `nix-shell -p`,
  gets just the nix icon. The red `▼` beside it is p10k's `direnv` segment, shown
  while a direnv environment is loaded. The `icon` is an emoji or
  a Nerd Fonts glyph stored as the raw character (Nix has no `\u` escapes); the
  logos are Nerd Fonts private-use codepoints such as `nf-md-language_javascript`,
  not Unicode, and the Lean entry spells out `L∃∀N` because no Lean logo glyph
  exists. The `color` is a `#rrggbb` brand colour, drawn in truecolor, and each one
  has at least 5:1 contrast against the prompt's segment background
  (`POWERLEVEL9K_BACKGROUND`, 256-colour 233). Haskell, Lean and Python are
  lighter than their logos for that reason: a dark background alone cannot get
  the Lean and Python blues past 4.3:1.
- **direnv.** `home/toolchains.nix` writes `~/.local/care/<lang>/.envrc`
  (`use flake` on the matching shell) and trusts only those exact files
  (`whitelist.exact`). nix-direnv keeps the shell in `.direnv/`, a GC root, so
  `nh clean` does not collect it. The generated `.envrc` watches `toolchains.nix`
  and the flake files; a hand-written one for a project elsewhere
  (`use flake ~/.config/nixos#<lang>`) does not, and needs `nix-direnv-reload`
  after a registry change. direnv walks up, so project subfolders inherit it.
- **IDE launchers.** `home/jetbrains.nix` wraps each IDE named in an entry's
  `ides` so its `PATH` starts with that entry's packages: GoLand for `go`,
  WebStorm for `js`, CLion for `c`. These wrappers carry only the entry's
  packages, not the compiler `mkShell` adds to every dev shell: if cgo or
  node-gyp needs one inside GoLand or WebStorm, add `p.gcc` to the `go` or `js`
  entry. There is no direnv plugin, since projects under `~/.local/care/<lang>`
  get the toolchain from the wrapper anyway.
- **Bookmarks.** `home/zsh/zsh.nix` adds `lc<lang>`, which `cd`s to
  `~/.local/care/<lang>`.

**Stable tool paths.** An IDE setting that needs an absolute executable path
cannot use `PATH`, and a `/nix/store` path goes stale with every update. So
`~/.local/share/ide-tools/<ide>/bin/` links the same tools (a `/bin`-only
`buildEnv`, via `xdg.dataFile`) and is relinked at each activation. A setting
takes such a path written out in full, with the home directory expanded, as
CLion's toolchain settings do below.

**Generic binaries.** `modules/nix-ld.nix` enables `nix-ld`, so dynamically linked
executables built for other distributions start instead of failing with the
`stub-ld` error. That lets projects install their own tools with `pnpm install`,
such as Cypress, which downloads an Electron binary. The module extends the
`nix-ld` default libraries with what Electron loads: GTK 3 and GLib, ATK and
AT-SPI, NSS, NSPR, ALSA, Mesa's GBM and libdrm, DBus, CUPS, Pango, Cairo, expat,
xkbcommon, and the X11 client libraries. It also means pnpm
honours a project's `packageManager` pin: it downloads that release and runs it.

**GoLand.** It passes the Global GOPATH from its own settings (Settings > Go >
GOPATH) to every `go` command, so Nix cannot manage it. It has to be
`~/.local/share/go`, or GoLand creates `~/go`.

**CLion.** Its default toolchain builds with the bundled CMake, Ninja and GDB,
and CMake takes `cc`, `c++`, `ar` and `ranlib` from the `c` entry's `gcc` on the
wrapper's `PATH`. The entry's `cmake` and `make` are used only if a toolchain
in Settings > Build, Execution, Deployment > Toolchains names them, through
`~/.local/share/ide-tools/clion/bin/`. nixpkgs marks CLion 2026.2.4.1 insecure
(NixOS/nixpkgs#590447) for a CVE in its bundled .NET runtime, which the nixpkgs
build replaces with its own patched .NET 10. `modules/nix.nix` permits that exact
version only: a newer CLion that is still flagged stops evaluation again, and
once nixpkgs ships one that is not, the permit can go.

### `env`

An entry's `env` is exported by its dev shell and by every zsh session
(`programs.zsh.sessionVariables`), and GUI applications inherit it from the
systemd user session after a login. It holds the XDG locations of each
toolchain's state (`GOPATH`, `GOMODCACHE`, `ELAN_HOME`, `OPAMROOT`,
`NPM_CONFIG_CACHE`).

### Lean

Nix provides only `elan` (the `lean` entry). The nixpkgs build patches the
toolchains it downloads. Each project pins its toolchain
in `lean-toolchain` and elan installs it into `~/.local/share/elan` on first use.
There is no `lean4` package and no elan `bin` directory on `PATH`: the `lean` and
`lake` on `PATH` are elan's proxies. Mathlib projects must not be built from
source; create them with `lake init <name> math`, which fetches the prebuilt
cache, and do not run `lake update` without a reason.

## Home directory

`~` holds no application state. The base directories are declared once
(`xdg.enable` in `home/xdg.nix`) and Nix follows them
(`use-xdg-base-directories`):

| | |
|---|---|
| `~/.config` | settings: `zsh`, `docker`, `vibe`, `librewolf` |
| `~/.local/share` | data worth keeping: `go`, `elan`, `opam`, `pnpm` |
| `~/.cache` | anything that can be downloaded again: `go/mod`, `npm`, zsh history |
| `~/.local/state` | history, logs, the Nix profile |
| `~/.local/care/<lang>` | projects, one folder each |

`~/Documents`, `Downloads`, `Music`, `Pictures` and `Videos` are the only visible
folders. `Desktop`, `Public`, `Templates` and `Projects` are pointed at `~`, which
is how `user-dirs.dirs` says "none", so they are not created.

The Nautilus sidebar is the file `~/.config/gtk-3.0/bookmarks`, which
`home/nautilus.nix` writes from its `sidebarFolders` list. GNOME's
`xdg-user-dirs-gtk` replaces that file at every login, which would turn the Nix
symlink into a plain file that Home Manager refuses to overwrite, so
`nautilus.nix` also switches its autostart entry off. The sidebar changes only
there.

A tool that insists on a dotdirectory in `~` is redirected where it is defined:
an `env` entry in `toolchains.nix` if it belongs to a toolchain, otherwise
`home.sessionVariables` in `home/xdg.nix`. Home Manager's LibreWolf module
hardcodes `~/.librewolf`, so `home/librewolf.nix` turns those files off and writes
the overrides to `~/.config/librewolf/librewolf`, which LibreWolf uses whenever
`~/.librewolf` does not exist.

What cannot be moved stays: `~/.ssh` (OpenSSH), `~/.pki` (NSS's shared certificate
database), `~/.java` (the JDK's preferences), `~/.claude` and `~/.claude.json`
(Claude Code), and `~/.zshenv`, the one stub that points zsh at `~/.config/zsh`.

## PrusaSlicer

The print and printer presets are defined in Nix, in `home/prusaslicer/`:
`print.nix` and `printer.nix` hold one attribute set per preset, and
`prusaslicer.nix` writes each as `~/.config/PrusaSlicer/<kind>/<name>.ini`, where
the file name is the preset name. The filament presets come from Spoolman, not from
Nix (see Spoolman below). `PrusaSlicer.ini` (selected presets, window state,
recent folders) and the `vendor/` and `cache/` directories (the Creality and
Prusa bundles PrusaSlicer downloads and updates itself) are state too. The
presets only name a vendor preset in `inherits`; the bundle behind it stays
PrusaSlicer's. No print or filament preset is limited to a printer: their
compatibility conditions are empty, so every preset shows for every printer.

A generated file has `key = value` lines, one per key, sorted, after a one-line
header. PrusaSlicer loads a user file on top of its own defaults, not on top of the
preset named in `inherits`, so every profile lists every key. To keep that
readable, the print profiles share a `base` set and override only what differs.
G-code keys are written as multi-line strings and passed through `gcode`, which
joins the lines with the literal `\n` PrusaSlicer stores.

The print and printer files are read-only symlinks into the Nix store, so "Save
preset" in the GUI cannot overwrite them. Change a value in `home/prusaslicer/`
and rebuild. To add a print or printer profile, add an attribute to the matching
file, named like the preset, and rebuild.

## Spoolman

`modules/services/spoolman.nix` enables `services.spoolman`. It listens on
`127.0.0.1:7912` only, because the firewall is off (`modules/networking.nix`) and
anything bound to `0.0.0.0` would be open to the network. Open
`http://127.0.0.1:7912` in a browser.

The SQLite database holds the remaining weight of every spool. It is state, not
configuration: it lives in `/var/lib/spoolman` (really `/var/lib/private/spoolman`,
since the unit uses `DynamicUser`), outside the repo and the Nix store, and is the
thing to back up.

Marlin cannot report how much filament a print used, so usage is entered by hand.

### Filament presets

Spoolman is the only place a filament's settings are edited. `spoolman-sync`
(`home/prusaslicer/spoolman-sync.sh`) writes one PrusaSlicer filament preset per
Spoolman filament into `~/.config/PrusaSlicer/filament/`, named vendor then
filament (vendor `eSUN`, filament `PLA Basic Blue` is the preset `eSUN PLA Basic
Blue`). The `prusa-slicer` on `PATH` is a wrapper that runs it first, so every
launch starts with current presets; run `spoolman-sync` by hand to refresh without
restarting. If Spoolman is down the last synced presets are used. Presets are only
read at startup, so restart PrusaSlicer after editing a filament.

A preset is built in three layers, later ones winning:

1. The stock values of the filament's material, `home/prusaslicer/materials.nix`
   (`PLA`, `TPU` and `PETG`: fans, ramming). A filament of another material
   is skipped with a message until that material is added there. A filament
   without both temperatures is skipped too, so a preset never falls back to the
   slicer's own temperatures.
2. What Spoolman holds: vendor, material, colour, density, diameter, price, the
   nozzle and bed temperatures (the first-layer ones follow them). The comment is
   not used.
3. The filament's extra fields. An extra field named like a key the preset already
   has is written as it is, so any key can be overridden by adding a field of that
   name under Settings in the web UI. `spoolman-sync` creates four of these:
   `first_layer_temperature`, `filament_max_volumetric_speed`, `min_print_speed`
   and `filament_retract_speed`. Any other extra field stays in Spoolman. It makes
   ten more, for reading there: `type` (Basic, Silk, High Speed), `nozzle_range`
   and `bed_range` (the maker's ranges), `drying` (temperature and time),
   `print_notes` (cautions that matter when printing), `td_value` (HueForge
   transmission distance), `k_value` (pressure advance), `gtin` (barcodes), and
   `retailer_link` and `maker_link` (where to buy). The web UI lists them in the
   order of `extras` in the script, so a new field goes where it belongs there.

A preset the script wrote is recognisable by its first line. It is overwritten on
the next sync, so "Save preset" on one is lost, and it is deleted once its filament
is gone from Spoolman. A preset made in the GUI under another name is left alone.
The extra fields and every value are in the database, so the database backup
covers them.

## Checking a change

```sh
nix flake check                              # evaluate everything
nixos-rebuild build --flake .#nixos          # build, do not activate
sudo nixos-rebuild dry-activate --flake .#nixos
redact check --staged                        # before committing
```
