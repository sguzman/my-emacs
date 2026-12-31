{ pkgs }:
let
  languageTools = import ./language-tools.nix { inherit pkgs; };
in {
  git = {
    file = ../emacs/layers/git.el;
    packages = epkgs: [ epkgs.magit epkgs.diff-hl ];
    tools = [ pkgs.git pkgs.diffutils ];
  };
  nix = {
    file = ../emacs/layers/nix.el;
    packages = epkgs: [ epkgs.nix-mode ];
    tools = [ languageTools.nib pkgs.alejandra ];
  };
  rust = {
    file = ../emacs/layers/rust.el;
    packages = epkgs: [ epkgs.rust-mode ];
    tools = [ pkgs.rust-analyzer pkgs.cargo pkgs.rustc ];
  };
  python = {
    file = ../emacs/layers/python.el;
    packages = epkgs: [ ];
    tools = [ pkgs.ty pkgs.ruff pkgs.python3 ];
  };
  lua = {
    file = ../emacs/layers/lua.el;
    packages = epkgs: [ epkgs.lua-mode ];
    tools = [ pkgs.lua-language-server pkgs.lua ];
  };
  javascript = {
    file = ../emacs/layers/javascript.el;
    packages = epkgs: [ ];
    tools = [ pkgs.typescript-language-server pkgs.typescript pkgs.nodejs ];
  };
  typescript = {
    file = ../emacs/layers/typescript.el;
    packages = epkgs: [ epkgs.typescript-mode ];
    tools = [ pkgs.typescript-language-server pkgs.typescript pkgs.nodejs ];
  };
  ruby = {
    file = ../emacs/layers/ruby.el;
    packages = epkgs: [ ];
    tools = [ pkgs.ruby-lsp ];
  };
  cpp = {
    file = ../emacs/layers/cpp.el;
    packages = epkgs: [ ];
    tools = [ pkgs.clang-tools ];
  };
  haskell = {
    file = ../emacs/layers/haskell.el;
    packages = epkgs: [ epkgs.haskell-mode ];
    tools = [ pkgs.haskell-language-server ];
  };
  lean = {
    file = ../emacs/layers/lean.el;
    packages = epkgs: [ ];
    tools = [ pkgs.lean4 ];
  };
  v = {
    file = ../emacs/layers/v.el;
    packages = epkgs: [ ];
    tools = [ pkgs.vlang languageTools.vls ];
  };
  blood = {
    file = ../emacs/layers/blood.el;
    packages = epkgs: [ ];
    tools = [ languageTools.blood ];
  };
}
