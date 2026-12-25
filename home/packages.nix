{ pkgs, inputs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  home.packages = with pkgs; [
    htop
    ncdu
    brightnessctl
    speedtest-cli
    librewolf
    thunar
    obs-studio
    grim
    slurp
    wl-clipboard
    pavucontrol
    mangohud
    protonup-qt
    pciutils
    playerctl
    swaybg
    inputs.zapfast.packages.${system}.default
    inputs.yapfast.packages.${system}.default
  ];
}
