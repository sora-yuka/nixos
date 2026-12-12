# ─────────────────────────────────────────────────────────────────────
# Developer tools needed at the system level.
# ─────────────────────────────────────────────────────────────────────
{ ... }:

{
  virtualisation.docker.enable = true;

  # Lets normal Linux binaries (downloaded, pip/npm wheels, VS Code
  # extensions) run on NixOS.
  programs.nix-ld.enable = true;
}
