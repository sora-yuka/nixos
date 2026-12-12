# ─────────────────────────────────────────────────────────────────────
# Home settings shared by ALL machines (for user "copa").
# ─────────────────────────────────────────────────────────────────────
{ lib, ... }:

{
  imports = [
    ./terminal.nix        # zsh, aliases, prompt
    ./git.nix             # git + GitHub SSH key
    ./vim.nix             # vim
    ./gtk-theme.nix       # GTK theme, icons, cursor
    ./gtk-extensions.nix  # GNOME shell extensions
    ./spicetify.nix       # themed Spotify
  ];

  # Our own on/off switch. Set it to false to skip big apps
  # (the "workmachine-lite" install does this).
  options.custom.heavyApps.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Big or unfree desktop apps. Disable for quick first install, enable later.
    '';
  };

  config = {
    # nh = a friendlier `nixos-rebuild` (pretty output, diffs) + auto-cleanup.
    # `nh os switch` builds the machine matching your hostname.
    programs.nh = {
      enable = true;
      clean.enable = true;
      flake = "/etc/nixos";
    };
  };
}
