# ─────────────────────────────────────────────────────────────────────
# Desktop: niri (Wayland compositor), sound, keyboard, media codecs.
# ─────────────────────────────────────────────────────────────────────
{ pkgs, lib, ... }:

let
  # GStreamer plugins, so GTK apps (nautilus previews, loupe, …) can
  # play audio/video.
  gstPlugins = with pkgs.gst_all_1; [
    gstreamer
    gst-plugins-base
    gst-plugins-good
    gst-plugins-bad
    gst-plugins-ugly
    gst-libav
  ];
in
{
  programs.niri.enable = true;
  programs.dconf.enable = true;   # settings store used by GTK apps
  security.polkit.enable = true;  # lets apps ask for admin rights

  # Sound.
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # Keyboard: English + Russian, switch with Shift+CapsLock.
  services.xserver.xkb = {
    layout = "us,ru";
    options = "grp:shift_caps_toggle";
  };

  # File pickers / screen sharing for sandboxed apps.
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.common.default = [ "gtk" ];
  };

  environment.systemPackages = gstPlugins;
  environment.sessionVariables.GST_PLUGIN_SYSTEM_PATH_1_0 =
    lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" gstPlugins;

  # Lets zsh find completions installed by system packages.
  environment.pathsToLink = [ "/share/zsh" ];
}
