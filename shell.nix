{pkgs ? import <nixpkgs> {}}:
pkgs.mkShell {
  packages = with pkgs; [
    nixd # nix lsp
    nil
    alejandra # nix formatter
  ];
}
