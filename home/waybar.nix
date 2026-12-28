# vim: et:ts=2:sw=2
{ config, lib, pkgs, flakes, ... }:
let
  barBackground = "#080d1b";
  neonCyan = "#73f5ff";
in {
  home.packages = with pkgs; [ adwaita-icon-theme brightnessctl ];

  programs.waybar = {
    enable = true;
    systemd.enable = true;
    package = pkgs.waybar.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ./waybar-pages.patch ];
    });

    settings.default = let
      escape = builtins.fromJSON;
      swaync-client = lib.getExe' config.services.swaync.package "swaync-client";
    in {
      layer = "top";
      height = 34;
      position = "bottom";
      mod = "dock";
      gtk-layer-shell = true;
      passthrough = false;

      modules-left = [ "tray" "hyprland/workspaces" ];
      modules-center = [ "hyprland/window" ];
      modules-right = [ "group/pages" ];

      "group/pages" = {
        orientation = "horizontal";
        stack = true;
        modules = [ "group/status" "group/audio" "group/system" ];
      };

      "group/status" = {
        orientation = "inherit";
        title = "Status";
        icon-name = "network-wireless-symbolic";
        modules = [ "network" "clock" "custom/notifications" ];
      };

      "group/audio" = {
        orientation = "inherit";
        title = "Audio and brightness";
        icon-name = "audio-volume-high-symbolic";
        modules = [ "pulseaudio" "pulseaudio#microphone" "backlight" ];
      };

      "group/system" = {
        orientation = "inherit";
        title = "System";
        icon-name = "preferences-system-symbolic";
        modules = [ "cpu" "memory" "battery" ];
      };

      "custom/notifications" = let
        bell = "preferences-system-notifications-symbolic";
        quietBell = "notifications-disabled-symbolic";
      in {
        exec = ''
          ${swaync-client} --subscribe-waybar | ${lib.getExe pkgs.jq} --unbuffered -c '
            if .text == "0" then
              .text = ""
            else
              .class |= ([.] | flatten) + ["has-count"] |
              .text |= (
                (if tonumber > 9 then "*" else . end) |
                "<span foreground=\"${barBackground}\">\(.)</span>"
              )
            end
          '
        '';
        return-type = "json";
        restart-interval = 5;
        exec-on-event = false;
        # Waybar renders this directive as a separate GTK image before the label.
        format = ''\0icon\1f{icon}\n{text}'';
        icon = true;
        icon-size = 15;
        icon-spacing = 0;
        format-icons = {
          none = bell;
          notification = bell;
          inhibited-none = bell;
          inhibited-notification = bell;
          dnd-none = quietBell;
          dnd-notification = quietBell;
          dnd-inhibited-none = quietBell;
          dnd-inhibited-notification = quietBell;
        };
        tooltip-format = "{tooltip}";
        on-click = "${swaync-client} --toggle-panel --skip-wait";
        on-click-right = "${swaync-client} --toggle-dnd --skip-wait";
      };

      tray = {
        icon-size = 15;
        spacing = 8;
      };

      "hyprland/window" = {
        max-length = 60;
        icon = true;
        icon-size = 16;
      };

      clock = {
        format = "{:%R}";
        tooltip-format = "<big>{:%A, %d %B}</big>\n<tt><small>{calendar}</small></tt>";
      };

      backlight = let
        light = value: "brightnessctl set ${value}";
      in {
        device = "intel_backlight";
        format = "{icon} {percent}%";
        format-icons = [
          (escape ''"\udb80\udcde"'')
          (escape ''"\udb80\udcdf"'')
          (escape ''"\udb80\udce0"'')
        ];
        on-click = light "20%";
        on-click-middle = light "40%";
        on-click-right = light "60%";
        on-scroll-up = light "+5%";
        on-scroll-down = light "5%-";
      };

      battery = {
        states = {
          warning = 30;
          critical = 20;
        };
        format = "{icon} {capacity}%";
        format-icons = [ "󰂃" "󰁺" "󰁼" "󰁾" "󰂀" "󰂂" "󰁹" ];
        format-charging = "󰂄 {capacity}%";
        format-plugged = "󰂄 {capacity}%";
        format-discharging-warning = "󰁻 {capacity}%";
        format-discharging-critical = "󰂃 {capacity}%";
      };

      pulseaudio = {
        format = "{icon} {volume}%";
        tooltip = false;
        format-muted = escape ''"\udb81\udf5f Muted"'';
        on-click = "pamixer -t";
        on-scroll-up = "pamixer -i 5";
        on-scroll-down = "pamixer -d 5";
        scroll-step = 5;
        format-icons = {
          headphone = escape ''"\udb80\udecb"'';
          hands-free = escape ''"\udb80\udecb"'';
          headset = escape ''"\udb80\udece"'';
          phone = escape ''"\uf095"'';
          portable = escape ''"\uf10b"'';
          car = escape ''"\uf1b9"'';
          default = [
            (escape ''"\udb81\udd7f"'')
            (escape ''"\udb81\udd80"'')
            (escape ''"\udb81\udd7e"'')
          ];
        };
      };

      "pulseaudio#microphone" = {
        format = "{format_source}";
        format-source = escape ''"\udb80\udf6c {volume}%"'';
        format-source-muted = escape ''"\udb80\udf6d Muted"'';
        on-click = "pamixer --default-source -t";
        on-scroll-up = "pamixer --default-source -i 5";
        on-scroll-down = "pamixer --default-source -d 5";
      };

      network = {
        format = "󰈀";
        format-ethernet = "󰈀";
        format-wifi = "{icon}";
        format-icons = [ "󰤯" "󰤟" "󰤢" "󰤥" "󰤨" ];
        format-disconnected = "󰤮";
        format-disabled = "󰤭";
        tooltip-format = escape ''"\udb81\udef3 {ifname} via {gwaddr}"'';
        tooltip-format-ethernet = "{ifname}\n{ipaddr}/{cidr}";
        tooltip-format-wifi = "{essid} ({signalStrength}%)\n{ipaddr}/{cidr}";
        tooltip-format-disconnected = "Disconnected";
        tooltip-format-disabled = "Wi-Fi disabled";
      };

      cpu = {
        interval = 10;
        format = escape ''"\uf4bc {}%"'';
      };

      memory = {
        interval = 10;
        format = escape ''"\ue266 {}%"'';
      };
    };

    style = with flakes.colors; ''
      @define-color base ${barBackground};
      @define-color text #${bright.white};
      @define-color muted #${white};
      @define-color cyan ${neonCyan};
      @define-color magenta #fe83e6;
      @define-color warning #${bright.yellow};
      @define-color critical #${bright.red};
    '' + builtins.readFile ./waybar.css;
  };
}
