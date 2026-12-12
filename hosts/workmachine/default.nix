# ─────────────────────────────────────────────────────────────────────
# workmachine — desktop PC.
#
# Only things specific to THIS machine live here.
# Shared settings (user, desktop, boot, …) are in ../../modules/nixos.
# ─────────────────────────────────────────────────────────────────────
{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix  # disks & kernel modules (auto-generated)
    ./nvidia.nix                  # GPU driver + suspend fix
    ../../modules/nixos           # settings shared by all machines
  ];

  networking.hostName = "workmachine";

  # Your home folder config (apps, dotfiles) for user "copa".
  home-manager.users.copa = import ./home.nix;

  # Gaming.
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };
  programs.gamemode.enable = true;

  # The NixOS version this machine was FIRST installed with.
  # Do NOT change it when upgrading — it is not "the current version".
  system.stateVersion = "26.05";
}
