{
  wayland.windowManager.mango = {
    enable = true;

    settings = {
      border_radius = 6;
      blur = 0;
      animation_duration_open = 250;
      animation_duration_close = 200;

      bind = [
        "SUPER,Return,spawn,ghostty"
        "SUPER,q,killclient"
      ];
    };
  };
}
