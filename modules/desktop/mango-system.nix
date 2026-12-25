{ pkgs, ... }:

{
  programs.mango.enable = true;
  programs.dconf.enable = true;

  fonts = {
    fontconfig = {
      enable = true;
      defaultFonts = {
        monospace = [ "Monocraft" "JetBrainsMono Nerd Font" ];
        sansSerif = [ "Monocraft" "JetBrainsMono Nerd Font" ];
        serif = [ "Monocraft" "JetBrainsMono Nerd Font" ];
      };
    };
    packages = with pkgs; [
      monocraft
      nerd-fonts.jetbrains-mono
    ];
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
  };
}
