# vim: et:ts=2:sw=2
{ config, lib, pkgs, ... }:
let
  audioPicker = pkgs.writeShellApplication {
    name = "swaync-audio-picker";
    runtimeInputs = [
      config.programs.wofi.package
      config.services.swaync.package
      pkgs.pulseaudio
      pkgs.libnotify
    ];
    text = ''
      exec ${lib.getExe pkgs.python3} ${./swaync-audio.py} "$@"
    '';
  };
in {
  services.swaync = {
    enable = true;
    settings = {
      positionX = "right";
      positionY = "top";
      layer = "overlay";
      layer-shell = true;
      cssPriority = "user";
      control-center-margin-top = 10;
      control-center-margin-bottom = 10;
      control-center-margin-right = 10;
      control-center-margin-left = 10;
      notification-icon-size = 32;
      notification-body-image-height = 128;
      notification-body-image-width = 200;
      timeout = 10;
      timeout-low = 5;
      timeout-critical = 0;
      fit-to-screen = true;
      control-center-width = 400;
      control-center-height = 650;
      notification-window-width = 350;
      keyboard-shortcuts = true;
      image-visibility = "when-available";
      transition-time = 200;
      hide-on-clear = false;
      hide-on-action = true;
      script-fail-notify = true;

      widgets = [
        "dnd"
        "buttons-grid#audio-devices"
        "volume"
        "title"
        "notifications"
        "mpris"
      ];

      widget-config.title = {
        text = "Notifications";
        clear-all-button = true;
        button-text = "Clear";
      };

      widget-config.dnd.text = "Do not disturb";

      widget-config."buttons-grid#audio-devices" = {
        buttons-per-row = 2;
        actions = [
          { label = "Output"; command = "${lib.getExe audioPicker} sink"; }
          { label = "Microphone"; command = "${lib.getExe audioPicker} source"; }
        ];
      };

      widget-config.volume = {
        label = "";
        expand-button-label = "";
        collapse-button-label = "";
        show-per-app = true;
        show-per-app-icon = true;
        show-per-app-label = false;
      };

      widget-config.mpris = {
        autohide = true;
        image-size = 85;
        image-radius = 5;
      };
    };
  };

  xdg.configFile."swaync/style.css".source = lib.mkForce (pkgs.writeText "swaync-style.css" ''
    @import url("${config.services.swaync.style}");

    .widget-buttons-grid.audio-devices {
      padding-top: 6px;
    }

    .widget-buttons-grid.audio-devices > flowbox > flowboxchild > button {
      background: alpha(currentColor, 0.09);
      border-radius: 7px;
      margin: 0 2px;
      padding: 6px 12px;
    }

    .widget-buttons-grid.audio-devices > flowbox > flowboxchild > button:hover {
      background: alpha(currentColor, 0.18);
    }

    .widget-buttons-grid.audio-devices > flowbox > flowboxchild > button > label {
      font-size: 1rem;
    }
  '');

  catppuccin.swaync = {
    enable = true;
    font = "NotoSans Nerd Font Propo";
    flavor = "mocha";
  };
}
