# vim: et:ts=2:sw=2
{ pkgs, flakes, ... }: {
  imports = [
    ./hardware.nix

    flakes.nixos-hardware.nixosModules.lenovo-thinkpad-x1-yoga
    flakes.vinput.nixosModules.default
  ];

  home-manager.users.${flakes.me.user}.imports = [ ./home.nix ];

  networking.hostName = "ziczac";
  time.timeZone = "Asia/Shanghai";
  system.stateVersion = "26.05";

  programs.vinput = {
    enable = true;
    package = flakes.vinput.packages.${pkgs.stdenv.hostPlatform.system}.default;
    language = "en";
  };
  users.users.${flakes.me.user}.extraGroups = [ "ydotool" ];

  services.vinput-asr = {
    enable = true;
    device = "NPU";
    language = "en";
  };
  systemd.services.vinput-asr.serviceConfig.SupplementaryGroups = [ "render" ];

  security.pki.certificateFiles = [
    ./rootCA.pem
    ./mDNS.pem
  ];
}
