{ pkgs }:
{
  git = {
    file = ../emacs/layers/git.el;
    packages = epkgs: [ epkgs.magit ];
    tools = [ pkgs.git ];
  };
  nix = {
    file = ../emacs/layers/nix.el;
    packages = epkgs: [ epkgs.nix-mode ];
    tools = [ pkgs.nixd pkgs.alejandra ];
  };
  rust = {
    file = ../emacs/layers/rust.el;
    packages = epkgs: [ epkgs.rust-mode ];
    tools = [ pkgs.rust-analyzer ];
  };
  python = {
    file = ../emacs/layers/python.el;
    packages = epkgs: [ ];
    tools = [ pkgs.ty pkgs.ruff ];
  };
}
