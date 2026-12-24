{ pkgs, ... }:

{
  home.packages = with pkgs; [
    htop
    ncdu
    brightnessctl
    speedtest-cli
    librewolf
  ];
}
