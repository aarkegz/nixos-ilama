{ config, pkgs, ... }:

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

    programs.tmux = {
      enable = true;

      mouse = true;
      terminal = "screen-256color";
      extraConfig = ''
        # True color support (Tc)
        set -as terminal-features ",xterm-256color:RGB"

        # Ensure clipboard works across different environments
        set -s set-clipboard on

        # Handle OSC 52 pastes
        set -ag terminal-overrides ",xterm-256color:Ms=\\E]52;c;%p2%s\\7"
      '';
    };

    programs.fastfetch.enable = true;

    programs.git = {
      enable = true;

      settings = {
        init.defaultBranch = "main";

        user = {
          name = "aarkegz";
          email = "aarkegz@gmail.com";
        };

        core.autocrlf = "input";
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

    # XDG overrides.
    xdg = {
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
          "${pkgs.coreutils}/bin/env"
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
      };
    };
  };
}
