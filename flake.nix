{
  description = "Home-Manager module for Neovim config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      imports = [
        inputs.home-manager.flakeModules.home-manager
      ];

      flake.modules.generic.nvim = { pkgs, ... }: {
        environment.systemPackages = with pkgs; [ tree-sitter ];
      };

      flake.homeModules.nvim = { pkgs, lib, ... }: {
        programs.neovim = {
          enable = true;
          defaultEditor = true;
          sideloadInitLua = true;
          withRuby = false;
          withPython3 = false;
        };
        xdg.configFile."nvim" = {
          source = builtins.filterSource (
            path: type:
            let
              relativePath = lib.removePrefix "${toString ./.}/" (toString path);
            in
            !builtins.elem "relativePath" [
              ./devenv.lock
              ./devenv.nix
              ./devenv.yaml
              ./lazy-lock.json
            ]
          ) ./.;
          recursive = true;
        };

        xdg.desktopEntries = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          nvim = {
            name = "Neovim";
            genericName = "Text Editor";
            comment = "Edit text files";
            exec = "nvim %F";
            terminal = true;
            type = "Application";
            icon = "nvim";
            categories = [
              "Utility"
              "TextEditor"
              "Development"
            ];
            startupNotify = false;
            mimeType = [
              "text/english"
              "text/plain"
              "text/x-makefile"
              "text/x-c++hdr"
              "text/x-c++src"
              "text/x-chdr"
              "text/x-csrc"
              "text/x-java"
              "text/x-moc"
              "text/x-pascal"
              "text/x-tcl"
              "text/x-tex"
              "application/x-shellscript"
              "text/x-c"
              "text/x-c++"
            ];
          };
        };
      };
    };
}
