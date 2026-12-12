# ─────────────────────────────────────────────────────────────────────
# Home config for user "copa" on workmachine (managed by home-manager).
#
# Shared home settings (shell, git, vim, theme) are in ../../modules/home.
# Here: the apps you want on this machine.
# ─────────────────────────────────────────────────────────────────────
{ config, lib, pkgs, inputs, ... }:

let
  sys = pkgs.stdenv.hostPlatform.system; # "x86_64-linux"
in
{
  imports = [ ../../modules/home ];

  home.username = "copa";
  home.homeDirectory = "/home/copa";
  home.stateVersion = "26.05"; # same rule as system.stateVersion: don't change

  programs = {
    ghostty.enable = true;
    yazi.enable = true;
    fastfetch.enable = true;
    quickshell.enable = true;
  };

  services.cliphist = {
    enable = true;      # clipboard history
    allowImages = true;
  };

  # Search packages at https://search.nixos.org/packages
  home.packages = with pkgs; [
    # Nix tools
    nurl              # get hashes for fetchFromGitHub
    nixd              # Nix language server (editor autocomplete)
    nixfmt

    # CLI utilities
    zip
    unzip
    tree
    ripgrep
    fd
    jq
    fzf
    timg
    openssl
    zsh-completions
    cava
    claude-code

    # Wayland essentials
    xwayland-satellite
    wl-clipboard
    grim
    slurp

    # Desktop essentials
    swaybg
    waypaper-engine
    nautilus
    pavucontrol
    playerctl
  ] ++ lib.optionals config.custom.heavyApps.enable [
    # Big / unfree apps — skipped by the "workmachine-lite" install.
    vscode
    postman
    telegram-desktop
    inputs.zen-browser.packages.${sys}.default
    inputs.helium.packages.${sys}.default
    ffmpeg-full
    discord
    mangohud
    gnome-font-viewer
    devenv
    loupe
    cine
    onlyoffice-desktopeditors
  ];
}
