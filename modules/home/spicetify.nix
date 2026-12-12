# ─────────────────────────────────────────────────────────────────────
# Spotify with a theme and extensions (spicetify).
# Counts as a heavy app, so it's skipped by the "lite" install.
# ─────────────────────────────────────────────────────────────────────
{ config, pkgs, inputs, ... }:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];

  programs.spicetify = {
    enable = config.custom.heavyApps.enable;
    theme = spicePkgs.themes.hazy;

    enabledExtensions = with spicePkgs.extensions; [
      adblockify
      hidePodcasts
      shuffle
    ];

    enabledCustomApps = with spicePkgs.apps; [ marketplace ];
  };
}
