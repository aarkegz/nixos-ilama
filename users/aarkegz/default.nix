{
  config,
  pkgs,
  lib,
  ...
}:

{
  users.users.aarkegz = {
    isNormalUser = true;
    uid = 1000;
    description = "aarkegz";
    extraGroups = [
      "networkmanager"
      "wheel"
      "users"
    ];
    group = "aarkegz";

    shell = pkgs.zsh;
    packages = with pkgs; [
      kdePackages.kate
      kdePackages.kleopatra
      kdePackages.krdc
      kdePackages.spectacle
      vscode
      deskflow

      # Let rustup handle rust toolchains.
      rustup

      # Chrome handles sync (include plugins) by itself.
      google-chrome
    ];

    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILn2GYZbSZ+s2mftB/dkZmCnol52QyTPiJPpPdD3FxeD aarkegz+apfel@gmail.com"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGTv2xImfyQjWa4gYRXNkQrK8frfS46aFMzxemTmAgLC aarkegz+mandarine@gmail.com"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB8HKBLdpzQjX5hFDMxZ0yiJdBENaV5itwrSuhWg+9kN aarkegz+himbeere@gmail.com"
    ];
  };

  users.groups.aarkegz = {
    gid = 1000;
  };

  home-manager.users.aarkegz = { pkgs, config, ... }: {
    home.stateVersion = "26.11";

    programs.zsh = {
      enable = true;
      enableCompletion = true;

      antidote = {
        enable = true;

        plugins = [
          "zdharma-continuum/fast-syntax-highlighting"
          "zsh-users/zsh-autosuggestions"
        ];
      };

      shellAliases = {
        ls = "ls --color=auto";
        ll = "ls --color=auto -lFh";
        lla = "ls --color=auto -lFha";
        update = "sudo nixos-rebuild switch";
        list = "sudo nixos-rebuild list-generations";
        gc = "sudo nix-collect-garbage -d";
      };
    };

    programs.neovim = {
      enable = true;

      plugins = with pkgs.vimPlugins; [
        lazy-nvim
      ];

      initLua = builtins.readFile ./neovim.lua;
    };

    programs.zellij.enable = true;

    programs.fastfetch.enable = true;

    programs.git = {
      enable = true;

      settings = {
        init.defaultBranch = "main";

        user = {
          name = "aarkegz";
          email = "aarkegz@gmail.com";
          signingkey = "AF4DD781E985449F";
        };

        core.autocrlf = "input";

        commit.gpgsign = true;
      };
    };

    programs.plasma.enable = true;

    programs.konsole = {
      enable = true;

      defaultProfile = "Maple";

      profiles.Maple = {
        colorScheme = "Breeze";

        font = {
          name = "Maple Mono Normal NF CN";
          size = 10;
        };

        command = "${pkgs.zsh}/bin/zsh";
      };

      profiles.MapleLarger = {
        colorScheme = "Breeze";

        font = {
          name = "Maple Mono Normal NF CN";
          size = 11;
        };

        command = "${pkgs.zsh}/bin/zsh";
      };
    };

    programs.vscode = builtins.import ./vscode.nix {
      pkgs = pkgs;
      marketplace = pkgs.nix-vscode-extensions.vscode-marketplace;
    };

    programs.starship = {
      enable = true;
      enableZshIntegration = true;
    };

    programs.libreoffice = {
      enable = true;
      package = pkgs.libreoffice-qt;
    };

    programs.gpg.enable = true;

    services.gpg-agent = {
      enable = true;

      enableSshSupport = true;
      enableZshIntegration = true;

      pinentry.package = pkgs.pinentry-qt;

      # Long-lived cache for GPG keys to avoid frequent password prompts when
      # signing commits.
      defaultCacheTtl = 604800; # 7 days
      maxCacheTtl = 2592000; # 30 days
    };

    # XDG overrides.
    xdg = {
      # Use English names for the default folders.
      userDirs =
        let
          homeDir = config.home.homeDirectory;
        in
        {
          enable = true;
          createDirectories = true;

          desktop = "${homeDir}/Desktop";
          documents = "${homeDir}/Documents";
          download = "${homeDir}/Downloads";
          music = "${homeDir}/Music";
          pictures = "${homeDir}/Pictures";
          videos = "${homeDir}/Videos";
          templates = "${homeDir}/Templates";
          publicShare = "${homeDir}/Public";
        };

      # Google Chrome in English
      desktopEntries.google-chrome-english = {
        name = "Google Chrome (English)";
        exec =
          "env"
          + " LC_ALL=en_US.UTF-8"
          + " LANG=en_US.UTF-8"
          + " LC_ADDRESS=en_US.UTF-8"
          + " LC_IDENTIFICATION=en_US.UTF-8"
          + " LC_MEASUREMENT=en_US.UTF-8"
          + " LC_MESSAGES=en_US.UTF-8"
          + " LC_MONETARY=en_US.UTF-8"
          + " LC_NAME=en_US.UTF-8"
          + " LC_NUMERIC=en_US.UTF-8"
          + " LC_PAPER=en_US.UTF-8"
          + " LC_TELEPHONE=en_US.UTF-8"
          + " LC_TIME=en_US.UTF-8"
          + " LANGUAGE=en"
          + " ${pkgs.google-chrome}/bin/google-chrome %U";
        terminal = false;
        icon = "google-chrome";
        categories = [ "Network" ];
      };

      configFile = {
        "starship.toml".source = ./starship.toml;
      };

      dataFile = {
        "fcitx5/rime/default.custom.yaml".source = ./rime-default.custom.yaml;
        "fcitx5/rime/rime_ice.custom.yaml".source = ./rime-ice.custom.yaml;

        # Fix the issue of wrong locations of the default folders in KDE Dolphin.
        "user-places.xbel".force = true;
        "user-places.xbel".text =
          let
            homeDir = config.home.homeDirectory;
            customPlaces = [
              {
                name = "桌面";
                path = "${homeDir}/Desktop";
                icon = "folder-desktop";
              }
              {
                name = "文档";
                path = "${homeDir}/Documents";
                icon = "folder-documents";
              }
              {
                name = "下载";
                path = "${homeDir}/Downloads";
                icon = "folder-download";
              }
              {
                name = "音乐";
                path = "${homeDir}/Music";
                icon = "folder-music";
              }
              {
                name = "图片";
                path = "${homeDir}/Pictures";
                icon = "folder-pictures";
              }
              {
                name = "视频";
                path = "${homeDir}/Videos";
                icon = "folder-videos";
              }
              {
                name = "模板";
                path = "${homeDir}/Templates";
                icon = "folder-templates";
              }
              {
                name = "公共";
                path = "${homeDir}/Public";
                icon = "folder-public";
              }
            ];

            mkXbelEntry = p: ''
              <bookmark href="file://${p.path}">
                <title>${p.name}</title>
                <info>
                  <metadata owner="http://freedesktop.org">
                    <bookmark:icon name="${p.icon}"/>
                  </metadata>
                </info>
              </bookmark>
            '';
          in
          ''
            <?xml version="1.0" encoding="UTF-8"?>
            <xbel
              xmlns:bookmark="http://www.freedesktop.org/standards/desktop-bookmarks"
              xmlns:kdeconnect="http://www.kde.org"
              xmlns:mime="http://www.freedesktop.org/standards/shared-mime-info">
              ${lib.concatMapStrings mkXbelEntry customPlaces}
              <bookmark href="trash:/">
                <title>Trash</title>
                <info>
                  <metadata owner="http://freedesktop.org">
                    <bookmark:icon name="user-trash"/>
                  </metadata>
                  <metadata owner="http://www.kde.org">
                    <isSystemItem>true</isSystemItem>
                  </metadata>
                </info>
              </bookmark>
            </xbel>
          '';
      };
    };
  };
}
