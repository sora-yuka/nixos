# ─────────────────────────────────────────────────────────────────────
# Bootloader: GRUB (UEFI) with the YoRHa theme.
# useOSProber shows Windows / other Linux installs in the menu.
# ─────────────────────────────────────────────────────────────────────
{ pkgs, ... }:

let
  yorhaTheme = pkgs.fetchFromGitHub {
    owner = "OliveThePuffin";
    repo = "yorha-grub-theme";
    rev = "4d9cd37baf56c4f5510cc4ff61be278f11077c81";

    # To get the hash for a new rev, run:
    #   nurl https://github.com/OliveThePuffin/yorha-grub-theme <rev>
    hash = "sha256-XVzYDwJM7Q9DvdF4ZOqayjiYpasUeMhAWWcXtnhJ0WQ=";
  };
in
{
  boot.loader = {
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot"; # where the EFI partition is mounted
    };
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";     # "nodev" = UEFI install, no MBR
      default = 2;          # menu entry selected by default (0 = first)
      useOSProber = true;
      gfxmodeEfi = "1920x1080,auto";
      gfxpayloadEfi = "keep";
      theme = "${yorhaTheme}/yorha-1920x1080";
    };
    timeout = 7; # seconds before booting the default entry
  };
}
