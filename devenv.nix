{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

{
  packages = [pkgs.nixfmt];
  languages.nix.enable = true;
  languages.nix.lsp.package = pkgs.nil;
}
