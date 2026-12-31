{ pkgs, layers ? import ./default-layers.nix, includeTools ? true }:
let
  inherit (pkgs) lib;
  registry = import ./layers.nix { inherit pkgs; };
  unknown = lib.subtractLists (builtins.attrNames registry) layers;
  selected = map (name: registry.${name}) layers;
  features = [ "system-theme" "appearance" "navigation" "editing" "help" "diagnostics" "org" "terminal" "debug" ];
  emacs = if pkgs.stdenv.hostPlatform.isLinux then pkgs.emacs-pgtk else pkgs.emacs;
  epkgs = pkgs.emacsPackagesFor emacs;
  editor = epkgs.emacsWithPackages (packages:
    (with packages; [
      evil which-key vertico orderless marginalia consult evil-collection undo-fu avy
      spaceline nerd-icons nerd-icons-dired highlight-indent-guides
      persp-mode treemacs treemacs-evil transient expand-region multiple-cursors
      evil-surround helpful dape vterm
    ])
    ++ lib.concatMap (layer: layer.packages packages) selected);
  fonts = import ./fonts.nix { inherit pkgs; };
  tools = [ pkgs.ripgrep pkgs.fish pkgs.gdb ]
    ++ lib.optionals includeTools (lib.concatMap (layer: layer.tools) selected);
  compiled = pkgs.runCommand "my-emacs-byte-compiled" { } ''
    export HOME="$TMPDIR/home"
    export XDG_STATE_HOME="$TMPDIR/state"
    export MY_EMACS_DISABLE_NATIVE_COMP=1
    export MY_EMACS_COMPILE_DIR="$out"
    mkdir -p "$HOME" "$out/layers" "$out/features"
    cp ${../emacs/core.el} "$out/core.el"
    ${lib.concatMapStringsSep "\n" (name:
      ''cp ${../emacs/features}/${name}.el "$out/features/${name}.el"'') features}
    ${lib.concatMapStringsSep "\n" (name:
      ''cp ${registry.${name}.file} "$out/layers/${name}.el"'') layers}
    ${editor}/bin/emacs --batch --no-init-file --load ${./byte-compile.el}
  '';
  init = pkgs.writeText "my-emacs-init.el" ''
    ;;; my-emacs-init.el --- Generated launcher -*- lexical-binding: t; -*-
    (load "${compiled}/core.elc" nil nil t)
    (setq my-emacs-enabled-layers '(${lib.concatStringsSep " " layers})
          my-emacs-available-layers '(${lib.concatStringsSep " " (builtins.attrNames registry)}))
    ${lib.concatMapStringsSep "\n" (name:
      ''(load "${compiled}/features/${name}.elc" nil nil t)'') features}
    ${lib.concatMapStringsSep "\n" (name:
      ''(load "${compiled}/layers/${name}.elc" nil nil t)'') layers}
  '';
in
assert lib.assertMsg (unknown == [ ]) "my-emacs: unknown layers: ${lib.concatStringsSep ", " unknown}";
assert lib.assertMsg (builtins.length layers == builtins.length (lib.unique layers)) "my-emacs: duplicate layers";
pkgs.writeShellApplication {
  name = "my-emacs";
  runtimeInputs = tools;
  text = ''
    export FONTCONFIG_FILE=${fonts.config}
    exec ${editor}/bin/emacs --no-init-file --load ${init} "$@"
  '';
}
