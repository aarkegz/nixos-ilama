{ config, pkgs, ... }:

{
  programs.neovim = {
    enable = true;

    vimAlias = true;
    viAlias = true;
    defaultEditor = true;
  };
  programs.firefox.enable = true;
  programs.zsh.enable = true;
  programs.tmux.enable = true;

  programs.partition-manager.enable = true;
}
