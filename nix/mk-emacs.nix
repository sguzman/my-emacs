{ pkgs, layers ? [ "git" ] }:
let
  inherit (pkgs) lib;
  registry = import ./layers.nix { inherit pkgs; };
  unknown = lib.subtractLists (builtins.attrNames registry) layers;
  selected = map (name: registry.${name}) layers;
  emacs = if pkgs.stdenv.hostPlatform.isLinux then pkgs.emacs-pgtk else pkgs.emacs;
  epkgs = pkgs.emacsPackagesFor emacs;
  editor = epkgs.emacsWithPackages (packages:
    (with packages; [ evil which-key vertico orderless marginalia consult evil-collection ])
    ++ lib.concatMap (layer: layer.packages packages) selected);
  tools = [ pkgs.ripgrep ] ++ lib.concatMap (layer: layer.tools) selected;
  init = pkgs.writeText "my-emacs-init.el" ''
    (load "${../emacs/core.el}" nil nil)
    ${lib.concatMapStringsSep "\n" (layer: ''(load "${layer.file}" nil nil)'') selected}
  '';
in
assert lib.assertMsg (unknown == [ ]) "my-emacs: unknown layers: ${lib.concatStringsSep ", " unknown}";
assert lib.assertMsg (builtins.length layers == builtins.length (lib.unique layers)) "my-emacs: duplicate layers";
pkgs.writeShellApplication {
  name = "my-emacs";
  runtimeInputs = tools;
  text = ''
    exec ${editor}/bin/emacs --no-init-file --load ${init} "$@"
  '';
}
