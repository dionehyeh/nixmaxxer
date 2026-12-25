{ pkgs, lib, ... }:

let
  agyBin = lib.getExe pkgs.antigravity-cli;

  # Lean default for 8GB RAM & battery (omits the local headroom HTTP proxy).
  # To enable headroom later, append ",headroom" here and uncomment the proxy lines below.
  toklessTools = "rtk,caveman,ponytail,principles,codegraph,context-mode,projectmem";

  tokless = pkgs.buildGoModule rec {
    pname = "tokless";
    version = "1.0.27";

    src = pkgs.fetchFromGitHub {
      owner = "HoangP8";
      repo = "tokless";
      rev = "v${version}";
      hash = "sha256-gcNZHTfei6dfgOvipcOli+0UOhKVxPM8yzXFzQ3q668=";
    };

    vendorHash = "sha256-g+yaVIx4jxpAQ/+WrGKxhVeliYx7nLQe/zsGpxV4Fn4=";

    subPackages = [ "cmd/tokless" ];
    doCheck = false;

    meta = {
      description = "Unified token-reduction pipeline for coding harnesses";
      homepage = "https://github.com/HoangP8/tokless";
      license = lib.licenses.mit;
      mainProgram = "tokless";
    };
  };

  agyWrapper = pkgs.writeShellApplication {
    name = "agy";
    runtimeInputs = [
      pkgs.antigravity-cli
      tokless
      pkgs.nodejs
    ];
    text = ''
      # Escape hatch / prevents recursion if tokless invokes agy internally
      if [ "''${_AGY_WRAPPED:-0}" = "1" ]; then
        exec ${agyBin} "$@"
      fi

      # Keep quick metadata checks instant and avoid probing loops
      case "''${1:-}" in
        --version|-v|--help|-h)
          exec ${agyBin} "$@"
          ;;
      esac

      state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/tokless"
      stamp="$state_dir/antigravity-wired"
      current="${tokless}-${toklessTools}"

      # Re-wires automatically when Nix updates tokless or when toklessTools changes
      if [ ! -f "$stamp" ] || [ "$(< "$stamp")" != "$current" ]; then
        mkdir -p "$state_dir"
        _AGY_WRAPPED=1 tokless \
          --agents antigravity \
          --tools "${toklessTools}" \
          --no-project \
          --no-self-update
        # If you add headroom above, uncomment to keep it off at login:
        # _AGY_WRAPPED=1 tokless proxy autostart off
        printf '%s\n' "$current" > "$stamp"
      fi

      # If you add headroom above, uncomment to start it only when launching agy:
      # if ! _AGY_WRAPPED=1 tokless proxy status --agents antigravity >/dev/null 2>&1; then
      #   _AGY_WRAPPED=1 tokless proxy up --agents antigravity
      # fi

      exec ${agyBin} "$@"
    '';
  };
in
{
  # Don't add pkgs.antigravity-cli here too — both provide bin/agy and collide.
  home.packages = [
    tokless
    pkgs.nodejs
    agyWrapper
  ];
}
