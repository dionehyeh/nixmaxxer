{ ... }:

{
  imports = [
    ./packages.nix

    ./programs/ghostty.nix
    ./programs/walker.nix
    ./programs/fish.nix
    ./programs/neovim.nix
    ./programs/git.nix
    ./programs/fastfetch.nix

    ./desktop/mango.nix
    ./desktop/theme.nix
  ];

  home.username = "nabil";
  home.homeDirectory = "/home/nabil";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
}
