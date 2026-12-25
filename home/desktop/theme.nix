{ config, pkgs, lib, ... }:

let
  themes = {
    everforest = {
      bg = "#1e2326";
      surface = "#272e33";
      surfaceAlt = "#374145";
      fg = "#d3c6aa";
      muted = "#859289";
      accent = "#a7c080";
      accent2 = "#7fbbb3";
      urgent = "#e67e80";
      mangoRoot = "0x1e2326ff";
      mangoBorder = "0x414b50ff";
      mangoFocus = "0xa7c080ff";
      mangoMax = "0x83c092ff";
      mangoUrgent = "0xe67e80ff";
      ghosttyTheme = "Everforest Dark Hard";
      nvimTheme = "everforest";
    };
    catppuccin = {
      bg = "#1e1e2e";
      surface = "#313244";
      surfaceAlt = "#45475a";
      fg = "#cdd6f4";
      muted = "#a6adc8";
      accent = "#cba6f7";
      accent2 = "#89b4fa";
      urgent = "#f38ba8";
      mangoRoot = "0x1e1e2eff";
      mangoBorder = "0x45475aff";
      mangoFocus = "0xcba6f7ff";
      mangoMax = "0x89b4faff";
      mangoUrgent = "0xf38ba8ff";
      ghosttyTheme = "Catppuccin Mocha";
      nvimTheme = "catppuccin";
    };
    rose-pine = {
      bg = "#191724";
      surface = "#1f1d2e";
      surfaceAlt = "#26233a";
      fg = "#e0def4";
      muted = "#908caa";
      accent = "#ebbcba";
      accent2 = "#9ccfd8";
      urgent = "#eb6f92";
      mangoRoot = "0x191724ff";
      mangoBorder = "0x403d52ff";
      mangoFocus = "0xebbcbbff";
      mangoMax = "0x9ccfd8ff";
      mangoUrgent = "0xeb6f92ff";
      ghosttyTheme = "Rose Pine";
      nvimTheme = "rosepine";
    };
  };

  mkWallpaper = name: t:
    pkgs.runCommand "wallpaper-${name}.png" { nativeBuildInputs = [ pkgs.librsvg ]; } ''
      cat > wall.svg <<'EOF'
      <svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">
        <defs>
          <linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
            <stop offset="0%" stop-color="${t.bg}"/>
            <stop offset="100%" stop-color="${t.surface}"/>
          </linearGradient>
        </defs>
        <rect width="1920" height="1080" fill="url(#g)"/>
        <circle cx="1520" cy="280" r="340" fill="${t.surfaceAlt}" opacity="0.35"/>
        <circle cx="420" cy="820" r="420" fill="${t.accent}" opacity="0.08"/>
        <circle cx="1480" cy="760" r="220" fill="${t.accent2}" opacity="0.08"/>
        <path d="M0 860 Q 480 740 960 840 T 1920 790 L 1920 1080 L 0 1080 Z" fill="${t.surfaceAlt}" opacity="0.22"/>
      </svg>
      EOF
      rsvg-convert -w 1920 -h 1080 wall.svg -o "$out"
    '';

  hexNoHash = s: lib.removePrefix "#" s;

  mkThemeFiles = name: t: {
    "themes/${name}/wallpaper.png".source = mkWallpaper name t;
    "themes/${name}/mango.conf".text = ''
      root_color = ${t.mangoRoot}
      border_color = ${t.mangoBorder}
      focus_color = ${t.mangoFocus}
      maximized_screen_color = ${t.mangoMax}
      urgent_color = ${t.mangoUrgent}
    '';
    "themes/${name}/ghostty.conf".text = ''
      theme = ${t.ghosttyTheme}
    '';
    "themes/${name}/nvim.lua".text = ''
      return { theme = "${t.nvimTheme}" }
    '';
    "themes/${name}/fish.fish".text = ''
      set -g fish_color_normal ${hexNoHash t.fg}
      set -g fish_color_command ${hexNoHash t.accent}
      set -g fish_color_param ${hexNoHash t.fg}
      set -g fish_color_quote ${hexNoHash t.accent2}
      set -g fish_color_redirection ${hexNoHash t.accent2}
      set -g fish_color_error ${hexNoHash t.urgent}
      set -g fish_color_comment ${hexNoHash t.muted}
      set -g fish_color_autosuggestion ${hexNoHash t.muted}
    '';
    "themes/${name}/mangobar.css".text = ''
      * {
        font-family: "Monocraft";
        font-size: 12px;
        font-weight: 600;
        color: ${t.fg};
        background-color: ${t.bg}cc;
        padding: 0px 9px;
        margin: 3px 2px;
        border-radius: 10px;
      }

      #bar,
      #bar.sel {
        background: none;
        margin: 6px 12px;
      }

      #tags {
        padding: 0px 9px;
      }

      #tags.active {
        background-color: ${t.accent};
        color: ${t.bg};
      }

      #tags.occupied {
        background-color: ${t.surfaceAlt}cc;
        color: ${t.fg};
      }

      #tags.urgent {
        background-color: ${t.urgent};
        color: ${t.bg};
      }

      #tags.empty {
        background-color: ${t.surface}99;
        color: ${t.muted};
      }

      #layout {
        background-color: ${t.surfaceAlt}cc;
        color: ${t.accent};
      }

      #custom-media {
        background-color: ${t.surface}cc;
        color: ${t.accent2};
      }

      #network.disconnected {
        background-color: ${t.urgent};
        color: ${t.bg};
      }

      #tray {
        background-color: ${t.bg}b3;
      }
    '';
  };

  themeNames = lib.concatStringsSep "\\n" (builtins.attrNames themes);

  themeSwitch = pkgs.writeShellScriptBin "theme-switch" ''
    set -euo pipefail
    cfg="$HOME/.config"
    themes_dir="$cfg/themes"
    choice="''${1:-}"

    if [ -z "$choice" ]; then
      choice=$(printf '${themeNames}\n' | vicinae dmenu -p "Theme") || exit 0
    fi

    [ -d "$themes_dir/$choice" ] || exit 1

    ln -sfn "$themes_dir/$choice" "$themes_dir/current"
    install -Dm644 "$themes_dir/$choice/mangobar.css" "$cfg/mangobar/style.css"
    install -Dm644 "$themes_dir/$choice/mango.conf" "$cfg/mango/theme.conf"
    install -Dm644 "$themes_dir/$choice/ghostty.conf" "$cfg/ghostty/theme.conf"
    install -Dm644 "$themes_dir/$choice/nvim.lua" "$cfg/nvim/lua/theme_override.lua"
    install -Dm644 "$themes_dir/$choice/fish.fish" "$cfg/fish/conf.d/theme.fish"

    systemctl --user restart swaybg || true
    systemctl --user restart mangobar || true
    mmsg -d reload_config >/dev/null 2>&1 || true
  '';
in
{
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    extraConfig = {
      XDG_SCREENSHOTS_DIR = "${config.home.homeDirectory}/Pictures/Screenshots";
      XDG_WALLPAPERS_DIR = "${config.home.homeDirectory}/Pictures/Wallpapers";
    };
  };

  gtk = {
    enable = true;
    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  };

  home.packages = [ themeSwitch ];

  xdg.configFile = lib.mkMerge (lib.mapAttrsToList mkThemeFiles themes);

  home.file = lib.mapAttrs' (name: t:
    lib.nameValuePair "Pictures/Wallpapers/${name}.png" { source = mkWallpaper name t; }
  ) themes // {
    "Pictures/Screenshots/.keep".text = "";
  };

  home.activation.initTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    cfg="${config.xdg.configHome}"
    themes_dir="$cfg/themes"
    active="everforest"
    if [ -L "$themes_dir/current" ]; then
      cand=$(basename "$(readlink "$themes_dir/current")")
      [ -d "$themes_dir/$cand" ] && active="$cand"
    fi
    ln -sfn "$themes_dir/$active" "$themes_dir/current"
    install -Dm644 "$themes_dir/$active/mangobar.css" "$cfg/mangobar/style.css"
    install -Dm644 "$themes_dir/$active/mango.conf" "$cfg/mango/theme.conf"
    install -Dm644 "$themes_dir/$active/ghostty.conf" "$cfg/ghostty/theme.conf"
    install -Dm644 "$themes_dir/$active/nvim.lua" "$cfg/nvim/lua/theme_override.lua"
    install -Dm644 "$themes_dir/$active/fish.fish" "$cfg/fish/conf.d/theme.fish"
  '';

  systemd.user.services.swaybg = {
    Unit = {
      Description = "Wayland wallpaper daemon";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${lib.getExe pkgs.swaybg} -i %h/.config/themes/current/wallpaper.png -m fill";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
