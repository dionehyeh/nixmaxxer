{
  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      add_newline = false;
      format = "$os$directory$git_branch$git_status$cmd_duration$line_break$character";

      os = {
        disabled = false;
        format = "[$symbol ](bold cyan)";
        symbols.NixOS = "";
      };

      directory = {
        format = "[󰉋 $path ](bold blue)";
        truncation_length = 3;
        truncate_to_repo = true;
      };

      git_branch = {
        format = "[ $branch ](bold purple)";
      };

      git_status = {
        format = "([$all_status$ahead_behind ](bold red))";
      };

      cmd_duration = {
        min_time = 1000;
        format = "[󱎫 $duration ](bold yellow)";
      };

      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
      };
    };
  };
}
