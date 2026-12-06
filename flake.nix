{
  description = "Flake for personal Neovim configuration";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    flake-parts.url = "github:hercules-ci/flake-parts";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      perSystem =
        {
          config,
          self',
          inputs',
          pkgs,
          lib,
          system,
          ...
        }:
        {
          homeModules.default = {
            programs.neovim = {
              enable = true;
              defaultEditor = true;
              sideloadInitLua = true;
              withRuby = false;
              withPython3 = false;
            };

            home.file."${config.xdg.configHome}/nvim" =
              let
                nvimConfig = builtins.filterSource (
                  path: type:
                  !builtins.elem (lib.removePrefix "${toString ./config}/" (toString path)) [
                    "lazy-lock.json"
                    "flake.nix"
                    "devenv.lock"
                    "devenv.nix"
                    "devenv.yaml"
                  ]
                ) ./.;
              in
              {
                recursive = true;
                source = nvimConfig;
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

          packages.default = pkgs.hello;
        };
    };
}
