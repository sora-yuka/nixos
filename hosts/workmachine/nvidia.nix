# ─────────────────────────────────────────────────────────────────────
# NVIDIA GTX 1070 Ti (Pascal) driver.
#
# Pascal cards need the CLOSED driver (open = false) and the 580 series,
# which is the last driver branch that supports them.
# ─────────────────────────────────────────────────────────────────────
{ config, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # needed by Steam / 32-bit games
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    open = false;
    modesetting.enable = true; # required for Wayland (niri)
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;

    # ── Suspend / resume ──────────────────────────────────────────────
    # When the PC sleeps, the GPU loses everything in its video memory.
    # This turns on the nvidia-suspend / nvidia-resume services, which
    # copy video memory to a file before sleep and back after wake-up.
    # Without it, apps glitch or crash after resume (Xid 13 errors).
    powerManagement.enable = true;

    # Where that file goes. It must be on a real disk with free space at
    # least the size of your VRAM (8 GB). If the driver can't write it,
    # suspend fails with "error -5" (Input/output error).
    moduleParams.nvidia.NVreg_TemporaryFilePath = "/var/tmp";
  };
}
