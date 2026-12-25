{ ... }:

{
  imports = [
    ./packages.nix
    ./programs/agy.nix
    ./programs/ghostty.nix
    ./programs/vicinae.nix
    ./programs/fish.nix
    ./programs/starship.nix
    ./programs/neovim.nix
    ./programs/git.nix
    ./programs/fastfetch.nix

    ./desktop/mango.nix
    ./desktop/mangobar.nix
    ./desktop/theme.nix
  ];

  home.username = "nabil";
  home.homeDirectory = "/home/nabil";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
}
