{ ... }:

{
  nixpkgs.config.allowUnfree = true;

  # nixpkgs flags this CLion for CVE-2026-111497 in its bundled .NET runtime
  # (NixOS/nixpkgs#590447), but its build swaps that runtime for nixpkgs' own
  # .NET 10, which already has the fix. Permitted for this exact version only,
  # for both CLion and the plugin build of it that home/jetbrains.nix makes.
  nixpkgs.config.permittedInsecurePackages = [
    "clion-2026.2.4.1"
    "clion-with-plugins-2026.2.4.1"
  ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    download-buffer-size = 524288000;
    http-connections = 100;
    max-jobs = "auto";
    use-xdg-base-directories = true;
  };
}
