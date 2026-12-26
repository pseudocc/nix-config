# vim: et:ts=2:sw=2
{ lib, ... }:
let
  lua = lib.generators.mkLuaInline;
  setScale = keys: scale: {
    _args = [
      keys
      (lua ''function()
              hl.monitor({ output = "eDP-1", mode = "highres", position = "auto", scale = ${builtins.toJSON scale} })
            end'')
    ];
  };

  voiceBindings = { press, release ? press, actions, device ? null, ignorePressMods ? false }:
    let
      deviceOptions = lib.optionalAttrs (device != null) { device.list = [ device ]; };
      pressOptions = deviceOptions // lib.optionalAttrs ignorePressMods { ignore_mods = true; };
    in [
      {
        _args = [ press (lua "${actions}.press") ]
          ++ lib.optionals (device != null || ignorePressMods) [ pressOptions ];
      }
      {
        _args = [
          release
          (lua "${actions}.release")
          (deviceOptions // { release = true; transparent = true; ignore_mods = true; })
        ];
      }
    ];
in {
  imports = [ ./kanshi.nix ];

  services.hypriio = {
    enable = true;
    settings = {
      output = "eDP-1";
      restart-services = [ "hyprpaper.service" ];
    };
  };

  wayland.windowManager.hyprland.settings = lib.mkMerge [
    {
      monitor = {
        output = "eDP-1";
        mode = "highres";
        position = "auto";
        scale = "auto";
      };
      bind = lib.mkBefore [
        (setScale "SUPER + F1" 1)
        (setScale "SUPER + SHIFT + F1" "auto")
      ];
    }
    {
      vinputMakeHold._var = lua ''function(record, write)
          local held = false
          return {
            press = function()
              held = true
              hl.exec_cmd(record)
            end,
            release = function()
              if held then
                held = false
                hl.exec_cmd(write)
              end
            end,
          }
        end'';
      vinputRaw._var = lua ''vinputMakeHold("vinput record", "vinput write")'';
      vinputRules._var = lua ''vinputMakeHold("vinput record-rules", "vinput write-rules")'';

      bind = lib.mkAfter (voiceBindings {
        # KEY_F23 (evdev 193) is XF86TouchpadOff/XF86Assistant in xkeyboard-config 2.49.
        # Hyprland's code: syntax uses XKB keycodes (evdev + 8).
        press = "SUPER + SHIFT + code:201";
        release = "code:201";
        actions = "vinputRaw";
      }
      ++ voiceBindings {
        # Match physical KEY_RIGHTALT (evdev 100), not the sided modifier name.
        press = "code:108";
        actions = "vinputRules";
        device = "at-translated-set-2-keyboard";
        ignorePressMods = true;
      });
    }
  ];
}
