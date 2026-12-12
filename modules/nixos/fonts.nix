# ─────────────────────────────────────────────────────────────────────
# Fonts. Add a font: find it on search.nixos.org and add it to the list.
# "NF" / nerd-fonts = fonts with extra icons for terminals.
# ─────────────────────────────────────────────────────────────────────
{ pkgs, ... }:

let
  # Apple San Francisco fonts (not in nixpkgs, so we package them here).
  apple-sf-fonts = pkgs.stdenvNoCC.mkDerivation {
    name = "apple-san-francisco-fonts";

    src = pkgs.fetchFromGitHub {
      owner = "chris-short";
      repo = "apple-san-francisco-pro-fonts";
      rev = "91889afd7aad1e13b7d73e46d19522d8d0a90068";
      hash = "sha256-xdEd7N3c3NMs0Rrw8iDZVcGw14KBM+uFLKjDGsFuzRQ=";
    };

    installPhase = ''
      runHook preInstall
      find . -iname '*.otf' -exec install -Dm644 {} -t $out/share/fonts/opentype \;
      find . -iname '*.ttf' -exec install -Dm644 {} -t $out/share/fonts/truetype \;
      runHook postInstall
    '';
  };
in
{
  fonts.fontDir.enable = true;

  fonts.packages = with pkgs; [
    apple-sf-fonts
    fira-code
    jetbrains-mono
    maple-mono.truetype
    maple-mono.NF
    corefonts               # Arial, Times New Roman, …
    inter
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.iosevka
    nerd-fonts.meslo-lg
  ];

  # Some apps only look in /usr/share/fonts — point it at our fonts.
  systemd.tmpfiles.rules = [
    "L+ /usr/share/fonts - - - - /run/current-system/sw/share/X11/fonts"
  ];
}
