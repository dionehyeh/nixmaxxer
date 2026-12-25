{ config, pkgs, lib, ... }:

let
  nvchadStarter = pkgs.fetchFromGitHub {
    owner = "NvChad";
    repo = "starter";
    rev = "e3572e1f5e1c297212c3deeb17b7863139ce663e";
    hash = "sha256-xdLr6tlU9uA+wu0pqha2br0fdVm+1MjgjbB5awz9ICU=";
  };
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;

    extraPackages = with pkgs; [
      lua-language-server
      nil
      ripgrep
      fd
      gcc
      tree-sitter
      wl-clipboard
      unzip
      gnumake
    ];
  };

  home.activation.setupNvChad = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    nvim_dir="${config.xdg.configHome}/nvim"
    if [ ! -f "$nvim_dir/init.lua" ]; then
      mkdir -p "$nvim_dir"
      cp -rn "${nvchadStarter}/." "$nvim_dir/"
      chmod -R u+w "$nvim_dir"
      rm -f "$nvim_dir/lua/chadrc.lua"
    fi
  '';

  xdg.configFile."nvim/lua/chadrc.lua".text = ''
    ---@type ChadrcConfig
    local M = {}

    local ok, theme_cfg = pcall(require, "theme_override")
    M.base46 = {
      theme = ok and theme_cfg.theme or "everforest",
      transparency = true,
    }

    return M
  '';
}
