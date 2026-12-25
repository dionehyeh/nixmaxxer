{ pkgs, ... }:

let
  gpuScript = pkgs.writeShellScript "mangobar-gpu" ''
    igpu=""
    for f in /sys/class/drm/card*/device/gpu_busy_percent; do
      [ -r "$f" ] && igpu="$(cat "$f")%" && break
    done

    dgpu=""
    nv_status="/sys/bus/pci/devices/0000:01:00.0/power/runtime_status"
    if [ -r "$nv_status" ] && [ "$(cat "$nv_status")" = "active" ] && command -v nvidia-smi >/dev/null 2>&1; then
      dgpu_val=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -n1 | tr -d ' ')
      [ -n "$dgpu_val" ] && dgpu="/''${dgpu_val}%"
    fi

    if [ -n "$igpu" ] || [ -n "$dgpu" ]; then
      printf '󰢮 %s%s\n' "''${igpu:-?}" "$dgpu"
    fi
  '';

  mediaScript = pkgs.writeShellScript "mangobar-media" ''
    status=$(playerctl status 2>/dev/null || true)
    case "$status" in
      Playing) icon="󰐊" ;;
      Paused)  icon="󰏤" ;;
      *)       exit 0 ;;
    esac
    meta=$(playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null || true)
    meta=''${meta# - }
    [ -n "$meta" ] && printf '%s %s\n' "$icon" "$meta"
  '';
in
{
  services.mangobar = {
    enable = true;

    settings = {
      layer = "top";
      height = 34;
      buffer-scale = 1;
      sys-interval = 2;

      modules-left = [
        "workspaces"
        "layout"
      ];
      modules-center = [
        "custom/media"
      ];
      modules-right = [
        "tray"
        "cpu"
        "memory"
        "custom/gpu"
        "custom/storage"
        "network"
        "pulseaudio"
        "backlight"
        "battery"
        "clock#date"
        "clock#time"
      ];

      workspaces = {
        hide-empty = true;
        on-click = "activate";
        on-click-right = "toggle";
      };

      layout.format = "{}";

      "custom/media" = {
        exec = "${mediaScript}";
        interval = 2;
        max-length = 280;
        on-click = "playerctl play-pause";
        on-click-right = "playerctl next";
      };

      cpu.format = "󰻠 {load}%";
      memory.format = "󰍛 {}%";

      "custom/gpu" = {
        exec = "${gpuScript}";
        interval = 3;
      };

      "custom/storage" = {
        exec = "df -h / --output=avail | tail -1 | tr -d ' '";
        interval = 30;
        format = "󰋊 {}";
      };

      network = {
        format = "{icon} {ifname}";
        format-wifi = "{signal} {ssid}";
        format-disconnected = "{icon}";
        icon-wifi = "󰖩";
        icon-ethernet = "󰈀";
        icon-disconnected = "󰖪";
        signal-icons = [ "󰤯" "󰤟" "󰤢" "󰤥" "󰤨" ];
      };

      pulseaudio = {
        format = "{icon} {volume}%";
        format-muted = "󰝟";
        icons = [ "󰝟" "󰕿" "󰕾" ];
        scroll-step = 5;
        max-volume = 150;
      };

      backlight = {
        format = "{icon} {percent}%";
        icons = [ "󰃚" "󰃛" "󰃜" "󰃝" "󰃞" "󰃟" ];
        scroll-step = 2;
      };

      battery = {
        format = "{icon} {percent}%";
        icons = [ "󰂎" "󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹" ];
      };

      "clock#date".format = "󰃭 {:%b %d}";
      "clock#time".format = "󰥔 {:%H:%M}";

      tray = {
        icon-size = 16;
        spacing = 6;
      };
    };
  };
}
