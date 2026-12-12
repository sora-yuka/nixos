# ─────────────────────────────────────────────────────────────────────
# laptop
#
# Before the first build, generate the hardware file ON THE LAPTOP:
#   sudo nixos-generate-config --show-hardware-config \
#     > /etc/nixos/hosts/laptop/hardware-configuration.nix
#   git -C /etc/nixos add hosts/laptop/hardware-configuration.nix
# ─────────────────────────────────────────────────────────────────────
{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos
  ];

  networking.hostName = "laptop";

  home-manager.users.copa = import ./home.nix;

  system.stateVersion = "26.05";
}
