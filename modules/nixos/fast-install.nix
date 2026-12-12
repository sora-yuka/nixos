# ─────────────────────────────────────────────────────────────────────
# custom.fastInstall.enable = true  →  skip building documentation.
# Used by the "workmachine-lite" install to save time.
# ─────────────────────────────────────────────────────────────────────
{ config, lib, ... }:

{
  options.custom.fastInstall.enable =
    lib.mkEnableOption "build-time savings (no docs)";

  config = lib.mkIf config.custom.fastInstall.enable {
    documentation.nixos.enable = false;
    documentation.man.cache.enable = false;
    documentation.doc.enable = false;
    documentation.info.enable = false;
  };
}
