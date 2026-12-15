{ config, stateVersion, ... }:

{
  imports = [
    ./fonts.nix
    ./fragments.nix
    ./gapless.nix
    ./git/git.nix
    ./gnome/appearance.nix
    ./gnome/keybindings.nix
    ./gnome/slideshow.nix
    ./jetbrains.nix
    ./kitty/kitty.nix
    ./librewolf.nix
    ./nautilus.nix
    ./bin/bin.nix
    ./packages.nix
    ./prusaslicer/prusaslicer.nix
    ./toolchains.nix
    ./vis/vis.nix
    ./xdg.nix
    ./yazi/yazi.nix
    ./zathura.nix
    ./zsh/zsh.nix
  ];

  home.stateVersion = stateVersion;

  programs.home-manager.enable = true;

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 7d --keep 3";
    flake = "${config.home.homeDirectory}/.config/nixos";
  };

  programs.nix-your-shell = {
    enable = true;
    enableZshIntegration = true;
    nix-output-monitor.enable = false;
  };
}
