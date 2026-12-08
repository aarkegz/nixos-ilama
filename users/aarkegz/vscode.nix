{ pkgs, marketplace, ... }:
{
  enable = true;
  mutableExtensionsDir = false;

  profiles.default = {
    extensions = with marketplace; [
      # Remote connections
      ## SSH
      ms-vscode-remote.remote-ssh
      ms-vscode-remote.remote-ssh-edit
      ms-vscode.remote-explorer

      # Language supports
      ## Rust
      rust-lang.rust-analyzer
      barbosshack.crates-io

      ## Nix
      jnoortheen.nix-ide

      ## YAML
      redhat.vscode-yaml

      ## CSV
      mechatroner.rainbow-csv

      ## Marp
      marp-team.marp-vscode

      # File types
      ## PDF
      mathematic.vscode-pdf

      # Themes
      akamud.vscode-theme-onedark

      # Git
      waderyan.gitblame
      mhutchie.git-graph
    ];

    userSettings = ./vscode-settings.json;
  };
}
