# vim: et:ts=2:sw=2
{ config, lib, pkgs, flakes, ... }: {
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  environment.systemPackages = [
    pkgs.alsa-utils
    pkgs.pamixer
    config.services.pipewire.package.jack
    pkgs.gtk4.dev
  ];
  programs.dconf.enable = true;

  # Hyprlock talks to fprintd directly, so PAM only handles the password.
  security.pam.services.hyprlock.fprintAuth = false;

  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session = {
      command = "${lib.getExe pkgs.tuigreet} -t -s ${pkgs.hyprland}/share/wayland-sessions";
      user = flakes.me.user;
    };
  };
}
