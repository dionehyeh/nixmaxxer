{
  programs.fish = {
    enable = true;

    shellAliases = {
      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#nixos";
      testbuild = "sudo nixos-rebuild build --flake /etc/nixos#nixos";
    };

    interactiveShellInit = ''
      set -g fish_greeting ""
    '';
  };
}
