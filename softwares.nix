{ config, pkgs, ... }:

{
  programs.neovim = {
    enable = true;

    vimAlias = true;
    viAlias = true;
    defaultEditor = true;
  };
  programs.firefox.enable = true;
  programs.thunderbird = {
    enable = true;

    languagePacks = [ "zh-CN" ];
  };
  programs.zsh.enable = true;

  programs.partition-manager.enable = true;
}
