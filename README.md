# my-emacs

A Nix-native Emacs distribution with optional, Spacemacs-inspired layers. Nix supplies Emacs, packages and external tools. Emacs Lisp supplies editor behavior.

## Run

On x86_64 Linux with Nix flakes enabled:

```sh
nix run .
nix run .#development
nix flake check
```

The default starts the base configuration. The development example adds Git, Nix and Rust layers. It is an example profile, and the default leaves editing style and leader keys undecided. Use `my-emacs` from the built package to launch the editor. The wrapper leaves your existing Emacs init untouched and stores writable state in `$XDG_STATE_HOME/my-emacs/` or `~/.local/state/my-emacs/`. Emacs customization settings in that directory are loaded on startup.

## Home Manager

Add this repository as a flake input and import `inputs.my-emacs.homeManagerModules.default` into your Home Manager modules. Then configure

```nix
programs.my-emacs = {
  enable = true;
  layers = [ "git" "nix" "rust" ];
};
```

This installs the `my-emacs` command. The input can follow your system's `nixpkgs` to use the same package set. Existing Emacs installations and init files are left alone.

## Custom profiles

The flake exports `lib.mkMyEmacs`. In a consuming flake, build a profile with

```nix
inputs.my-emacs.lib.mkMyEmacs {
  inherit pkgs;
  layers = [ "rust" "nix" ];
}
```

Layers load in the specified order. Unknown and duplicate names are rejected. Each entry in `nix/layers.nix` declares its Emacs packages, external tools and Lisp file. Add a layer there and place its Lisp under `emacs/layers/`. The Rust layer starts Eglot for Rust buffers and includes rust-analyzer. Use a project development shell for the Rust toolchain itself.

## Development and verification

```sh
nix develop
nix flake check
```

The development shell includes Git and nixfmt. Run `nixfmt` on changed Nix files. Checks build the base and example profiles and run ERT tests in isolated writable state directories. The GitHub Actions workflow generates and commits the initial `flake.lock` after checks pass on main. Commit the lockfile when generating it locally with `nix flake lock`. Review input changes with `nix flake update` and run checks before committing.

The Linux package uses PGTK for native Wayland support. Graphical startup and interactive workflows still need human testing. Keybindings, completion, appearance and further layers remain open for selection.
