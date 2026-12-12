# ─────────────────────────────────────────────────────────────────────
# System settings shared by ALL machines.
#
# Each file below handles one topic. To turn a topic off on every
# machine, remove it from this list.
# ─────────────────────────────────────────────────────────────────────
{ pkgs, ... }:

{
  imports = [
    ./user.nix          # your user account + home-manager
    ./boot.nix          # GRUB bootloader + theme
    ./desktop.nix       # niri, sound, keyboard layout, media codecs
    ./fonts.nix         # all fonts
    ./login.nix         # login screen (custom.login.manager)
    ./dev.nix           # docker, nix-ld
    ./fast-install.nix  # custom.fastInstall.enable (used by workmachine-lite)
  ];

  # ── Nix itself ────────────────────────────────────────────────────
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true; # dedupe identical files in /nix/store

    # Faster downloads.
    http-connections = 50;
    max-substitution-jobs = 32;
    download-buffer-size = 268435456; # 256 MiB
  };

  # Delete old system versions once a week (keeps the last 14 days).
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Allow apps like vscode, discord, steam, nvidia.
  nixpkgs.config.allowUnfree = true;

  # ── Basics ────────────────────────────────────────────────────────
  networking.networkmanager.enable = true; # Wi-Fi: use `nmtui`
  time.timeZone = "Asia/Bishkek";
  i18n.defaultLocale = "en_US.UTF-8";

  # A few tools available system-wide, even for root (for emergencies).
  # Your everyday apps go in hosts/<machine>/home.nix instead.
  environment.systemPackages = with pkgs; [ git vim curl wget ];
}
