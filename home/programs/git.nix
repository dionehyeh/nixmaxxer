{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Nabil K Sabu";
        email = "nabilksabu55@gmail.com";
      };
      init.defaultBranch = "main";
      safe.directory = [ "/etc/nixos" ];
    };
  };
}
