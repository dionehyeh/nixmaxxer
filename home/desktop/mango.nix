{ pkgs, ... }:

let
  shotFull = pkgs.writeShellScript "shot-full" ''
    dir="$HOME/Pictures/Screenshots"
    mkdir -p "$dir"
    file="$dir/$(date +%Y%m%d-%H%M%S).png"
    grim "$file" && wl-copy < "$file"
  '';

  shotRegion = pkgs.writeShellScript "shot-region" ''
    dir="$HOME/Pictures/Screenshots"
    mkdir -p "$dir"
    file="$dir/$(date +%Y%m%d-%H%M%S).png"
    geom=$(slurp) || exit 0
    grim -g "$geom" "$file" && wl-copy < "$file"
  '';
in
{
  wayland.windowManager.mango = {
    enable = true;

    settings = {
      source_optional = "/home/nabil/.config/mango/theme.conf";

      root_color = "0x1e2326ff";
      border_color = "0x414b50ff";
      focus_color = "0xa7c080ff";
      maximized_screen_color = "0x83c092ff";
      urgent_color = "0xe67e80ff";

      border_px = 3;
      no_border_when_single = 0;
      border_radius = 6;
      gap_inner_horizontal = 6;
      gap_inner_vertical = 6;
      gap_outer_horizontal = 8;
      gap_outer_vertical = 8;

      blur = 0;
      shadows = 0;
      dim_enable = 0;

      animations = 1;
      layer_animations = 1;
      animation_type_open = "slide";
      animation_type_close = "slide";
      animation_duration_open = 180;
      animation_duration_close = 150;
      animation_duration_move = 200;
      animation_duration_tag = 200;

      layer_rule = [
        "animation_type_open:zoom,layer_name:vicinae"
        "animation_type_close:zoom,layer_name:vicinae"
      ];

      scroller_default_proportion = 0.8;
      scroller_default_proportion_single = 1.0;
      scroller_proportion_preset = "0.5,0.8,1.0";
      scroller_prefer_center = 1;

      tap_to_click = 1;
      tap_and_drag = 1;
      trackpad_natural_scrolling = 1;
      trackpad_disable_while_typing = 1;
      mouse_accel_profile = 1;

      tag_rule = map (id: "id:${toString id},layout_name:scroller") (builtins.genList (i: i + 1) 9);

      bind = [
        "SUPER,Return,spawn,ghostty"
        "SUPER,Space,spawn,vicinae toggle"
        "SUPER,w,spawn,librewolf"
        "SUPER,e,spawn,thunar"
        "SUPER+SHIFT,w,spawn,zapfast"
        "SUPER+SHIFT,d,spawn,yapfast"
        "SUPER+SHIFT,t,spawn,theme-switch"

        "SUPER,q,killclient"
        "SUPER,f,togglefullscreen"
        "SUPER,t,togglefloating"
        "SUPER,n,switch_layout"
        "SUPER,r,reload_config"
        "SUPER,Tab,toggleworkspaceoverview,all"
        "SUPER,equal,set_proportion,1.0"
        "SUPER,x,switch_proportion_preset"

        "SUPER,h,focusdir,left"
        "SUPER,j,focusdir,down"
        "SUPER,k,focusdir,up"
        "SUPER,l,focusdir,right"
        "SUPER,Left,focusdir,left"
        "SUPER,Down,focusdir,down"
        "SUPER,Up,focusdir,up"
        "SUPER,Right,focusdir,right"

        "SUPER+SHIFT,h,move_client,left"
        "SUPER+SHIFT,j,move_client,down"
        "SUPER+SHIFT,k,move_client,up"
        "SUPER+SHIFT,l,move_client,right"

        "none,Print,spawn,${shotFull}"
        "SHIFT,Print,spawn,${shotRegion}"

        "none,XF86AudioRaiseVolume,spawn,wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"
        "none,XF86AudioLowerVolume,spawn,wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        "none,XF86AudioMute,spawn,wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
        "none,XF86AudioMicMute,spawn,wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
        "none,XF86MonBrightnessUp,spawn,brightnessctl set +5%"
        "none,XF86MonBrightnessDown,spawn,brightnessctl set 5%-"
      ] ++ builtins.concatMap (i:
        let n = toString i; in [
          "SUPER,${n},view,${n}"
          "SUPER+SHIFT,${n},tag,${n}"
        ]
      ) (builtins.genList (i: i + 1) 9);
    };
  };
}
