# my-emacs

A Nix-native Emacs distribution with Evil modal editing, a Space leader and optional language layers.

## Start

On x86_64 Linux with Nix flakes enabled, run from this checkout

```sh
nix run .
nix run .#development
```

The default includes Git. The development example also enables Nix, Rust and Python. The launcher keeps your existing Emacs init untouched and stores writable state under `$XDG_STATE_HOME/my-emacs/` or `~/.local/state/my-emacs/`.

## Space leader

The leader works in Evil normal and visual states. Insert mode keeps Space for typing.

| Keys | Action |
| --- | --- |
| `SPC SPC` | Run an Emacs command |
| `SPC f f` / `SPC f s` / `SPC f r` | Find, save or reopen a file |
| `SPC b b` / `SPC b k` | Switch or kill a buffer |
| `SPC w w` / `SPC w s` / `SPC w v` / `SPC w d` | Navigate, split or close windows |
| `SPC p f` / `SPC p p` / `SPC p c` | Find project files, switch project or compile |
| `SPC s p` / `SPC s l` | Search a project or buffer |
| `SPC g s` | Magit status |
| `SPC m f` / `SPC m t` | Format or test using the active language layer |
| `SPC t t` / `SPC t f` / `SPC t c` | Toggle the theme, format on save, or Lisp byte compilation on save |

Which-key displays available bindings after a short pause. Vertico, Orderless, Marginalia and Consult provide completion and navigation. The initial theme is Modus Operandi.

## Fonts

Graphical frames use Monaspace Krypton with the same weight mapping as the RSCode profile. Krypton Bold (700) is the default face and Krypton ExtraBold (800) is the bold face. Both italic variants are included. The launcher supplies a private fontconfig configuration and leaves system fonts unchanged.

Terminal frames use the terminal emulator's font settings. The font-selection check runs in Nix; graphical rendering still depends on the local display.

## Lisp compilation

Each Nix build byte-compiles the bundled configuration and enabled layers. The launcher loads the resulting `.elc` files. After editing the checkout, run `nix run .` again to build and launch the updated configuration.

For writable local Emacs Lisp files, saving in `emacs-lisp-mode` also produces a neighboring `.elc` file. Use `SPC t c` to toggle this for the current buffer. Compilation does not evaluate the saved file in the running session. Use `M-x eval-buffer` when you want to apply its definitions immediately. Remote files, Nix store files and files marked `no-byte-compile` are skipped.

When Emacs supports native compilation, it also uses asynchronous native compilation with a writable cache under the my-emacs state directory. Set `MY_EMACS_DISABLE_NATIVE_COMP=1` to disable that behavior for a launch.

## Pins and build progress

Tack owns the package-source pin. `.tack/pins.toml` follows `nixos-26.11`, and `.tack/pins.lock.json` records the exact revision and hash. The flake imports that pin and has no separate nixpkgs input or `flake.lock`.

```sh
nix develop
tack look
tack update
nix flake check
```

Review and commit the lockfile diff after an update. The vendored Tack resolver is licensed under EUPL-1.2 in `LICENSE.tack`.

For visual build progress, use

```sh
nix run .#build
# Or, inside nix develop
rom build .#development
```

The development shell also supplies Fish, Starship, McFly, fzf, zoxide, fd and eza. It does not change your login shell.

## Language layers

The Nix layer provides nixd and Alejandra. Rust uses Eglot and rust-analyzer, with Cargo tests and language-server formatting. Python uses ty, Ruff and pytest commands. The project must provide its own toolchain and dependencies. Launch Emacs from the project's Nix development shell or activated environment so project commands inherit it. Format with `SPC m f`. Toggle format on save for a buffer with `SPC t f`. Tests run through `SPC m t` in the project root.

Language servers start when a supported buffer opens. Python tests require pytest in the project environment. V and Blood adapters remain open for later work.

## Home Manager

Import `inputs.my-emacs.homeManagerModules.default` and configure

```nix
programs.my-emacs = {
  enable = true;
  layers = [ "git" "nix" "rust" "python" ];
};
```

The module installs `my-emacs` using the consuming Home Manager configuration's `pkgs`. To use the exact standalone pin, build the flake's default package instead.

## Extend and verify

Add layers to `nix/layers.nix` and their Lisp files to `emacs/layers/`. The flake exports `lib.mkMyEmacs { inherit pkgs; layers = [ "git" "rust" ]; }` for custom profiles.

```sh
nix flake check
```

Checks build both profiles, run ERT tests for leader bindings and layer dependencies, and verify Tack and ROM are available. Graphical startup and live language-server sessions require an interactive test.
