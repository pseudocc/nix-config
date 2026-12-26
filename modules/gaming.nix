# vim: et:ts=2:sw=2
{ lib, pkgs, ... }: {
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
    fontPackages = with pkgs; lib.mkForce [
      noto-fonts-color-emoji
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts
    ];
  };

  zsetup.unfree = [
    "qq"
    "discord"
    "discord-unwrapped"
    "steam"
    "steam-original"
    "steam-unwrapped"
    "steam-run"
    "copilot-language-server"
  ];
}
