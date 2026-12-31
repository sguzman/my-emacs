# my-emacs

A Nix-native, Spacemacs-inspired Emacs distribution. Evil provides modal editing, Space opens the leader map, and Nix selects language layers and their tools. The interface includes a dashboard, a Spacemacs-style mode line, project breadcrumbs and file icons.

## Start

On x86_64 Linux with Nix flakes enabled, run from this checkout

~~~sh
nix run .
nix run .#development
~~~

The default enables Git, Nix, Rust, Python, Lua, JavaScript, TypeScript and V. Opening a supported file selects its major mode and starts the corresponding Eglot server automatically. The development profile keeps the earlier Git, Nix, Rust and Python selection. An all-language profile is also available

~~~sh
nix run .#languages
~~~

This profile includes Ruby, C/C++, Haskell, Lean and Blood as well. The default already downloads language servers, Rust tools, Node, Python and V tools. The all-language profile can download substantially more. The launcher keeps your existing Emacs init untouched and stores writable state under $XDG_STATE_HOME/my-emacs/ or ~/.local/state/my-emacs/.

## Space leader

Press Space in Evil normal, visual or motion state. Insert state keeps Space for typing. Which-key displays available bindings after a short pause.

| Keys | Action |
| --- | --- |
| SPC SPC | Run an Emacs command |
| SPC f D / SPC f t | Open the dashboard or Treemacs |
| SPC f f / SPC f s / SPC f r | Find, save or reopen a file |
| SPC b b / SPC b k / SPC b . | Switch, kill or open the buffer menu |
| SPC w w / SPC w s / SPC w v / SPC w d | Navigate, split or close windows |
| SPC w . | Open the window menu |
| SPC l l / SPC l n / SPC l p / SPC l d | Switch, cycle or delete a layout |
| SPC l s / SPC l r | Save or restore layouts |
| SPC p f / SPC p p / SPC p c | Find project files, switch project or compile |
| SPC s p / SPC s l | Search a project or buffer |
| SPC g s / SPC g b / SPC g d / SPC g l / SPC g w | Git status, blame, diff, log or worktrees |
| SPC m f / SPC m t | Format or test using the active language layer |
| SPC m g d / SPC m g r / SPC m g b | Find definitions, references or return |
| SPC m r / SPC m a | Rename or request Eglot code actions |
| SPC e l / SPC e n / SPC e p / SPC e b / SPC e a | List, navigate or inspect diagnostics |
| SPC x e / SPC x c / SPC x a | Expand a region or mark the next or all matches |
| SPC h f / SPC h v / SPC h k / SPC h o | Look up a function, variable, key or symbol |
| SPC h m / SPC h b / SPC h l | Describe mode, bindings or layers |
| SPC o a / SPC o c / SPC o l | Open Org agenda, capture or store a link |
| SPC a t / SPC a v | Open a Fish terminal in this or another window |
| SPC d d / SPC d b / SPC d n / SPC d s / SPC d c / SPC d q | Start, set a breakpoint, step, continue or quit debugging |
| SPC t a / SPC t t | Follow the system theme or toggle a session override |
| SPC t f / SPC t c | Toggle format on save or Lisp compilation on save |

Evil also provides modal editing and surround operations. The window and buffer menus stay open for repeated actions. Layouts use persp-mode and can be saved and restored manually.

## Torix movement

In Evil normal and visual states, use the inverted T on the keyboard.

| Key | Action |
| --- | --- |
| i | Up |
| j | Left |
| k | Down |
| l | Right |
| h | Enter insert state |

The window menu (SPC w .) uses the same directions. Insert state still types
normally. In operator-pending state, i remains the inner text-object prefix,
so diw still deletes an inner word. In visual state, use I w to select an
inner word and h to insert. Normal-state I still inserts at the first
nonblank character.

| Key | Action |
| --- | --- |
| Alt+j / Alt+l | Previous or next word |
| Alt+i / Alt+k | Scroll and move the cursor up or down about half a screen |
| SPC j | Label visible words and jump by typing a label |
| SPC k | Label visible lines and jump to one |
| SPC J | Type a character or short search, then choose a matching label |

These bindings work in normal and visual states. Vim's w and b remain
available. Avy uses the Torix home-row letters a s d f g h j k l for labels.
Press Escape to cancel a jump. If Alt is intercepted by the desktop or
terminal, check its shortcuts.

## Git gutter and display

Programming buffers show line numbers. In version-controlled files, diff-hl
marks added, changed and deleted lines in the left fringe. The Git layer also
updates these indicators while editing unsaved buffers. The terminal uses a
margin for indicators when no graphical fringe is available.

Use SPC g n or SPC g p to move between changes, SPC g h to inspect a change,
and SPC g s to open Magit status. The graphical menu bar and toolbar are hidden.
Commands remain available through SPC SPC.

## Fonts and appearance

Graphical frames use Monaspace Krypton with the same weight mapping as the RSCode profile. Krypton Bold (700) is the default face and Krypton ExtraBold (800) is the bold face. Both italic variants are included. The launcher supplies a private fontconfig configuration with Nerd Font symbols and leaves system fonts unchanged.

Terminal frames use the terminal emulator's font settings. The font-selection check runs in Nix. Graphical rendering still depends on the local display.

The theme follows the desktop color preference through the XDG desktop portal. If the portal has no preference or is unavailable, my-emacs checks `darkman get`. When neither reports a preference, it defaults to Modus Vivendi (dark). Modus Operandi is used for light mode. Changes are applied live through D-Bus signals, with a 60-second fallback check. Use SPC t t to override the theme for this session and SPC t a to resume following the system. Project file buffers show a breadcrumb in the header line. Programming buffers enable indentation guides.

## Lisp compilation

Each Nix build byte-compiles the bundled core, features and enabled layers. The launcher loads the resulting .elc files. After editing the checkout, run nix run . again to build and launch the updated configuration.

For writable local Emacs Lisp files, saving in emacs-lisp-mode also produces a neighboring .elc file. Use SPC t c to toggle this for the current buffer. Compilation does not evaluate the saved file in the running session. Use M-x eval-buffer to apply its definitions immediately. Remote files, Nix store files and files marked no-byte-compile are skipped.

When Emacs supports native compilation, it also uses asynchronous native compilation with a writable cache under the my-emacs state directory. Set MY_EMACS_DISABLE_NATIVE_COMP=1 to disable that behavior for a launch.

## Pins and build progress

Tack owns the package-source and nib source pins. .tack/pins.toml follows nixos-26.11, and .tack/pins.lock.json records the exact revision and hash. The flake imports that pin and has no separate nixpkgs input or flake.lock.

~~~sh
nix develop
tack look
tack update
nix flake check
~~~

Review and commit the lockfile diff after an update. The vendored Tack resolver is licensed under EUPL-1.2 in LICENSE.tack.

For visual build progress, use

~~~sh
nix run .#build
# Or, inside nix develop
rom build .#development
~~~

The development shell also supplies Fish, Starship, McFly, fzf, zoxide, fd and eza. It does not change your login shell.

## Language layers

| Layer | Integration |
| --- | --- |
| Git | Magit and diff-hl |
| Nix | nix-mode, Manic Systems nib and Alejandra |
| Rust | rust-mode, rust-analyzer, Cargo and rustc |
| Python | python-mode, ty, Ruff and pytest commands |
| Lua | lua-mode and lua-language-server |
| JavaScript | js-mode, JSX support and typescript-language-server |
| TypeScript | typescript-mode, basic TSX highlighting and typescript-language-server |
| Ruby | ruby-mode, ruby-lsp and a configurable test command |
| C/C++ | Built-in modes and clangd |
| Haskell | haskell-mode, HLS and Cabal tests |
| Lean | Basic Lean 4 mode and the Lean server |
| V | Basic V mode, VLS and V tests |
| Blood | Basic syntax mode and Blood tests |

The language servers start when supported buffers open. Use M-x eglot-events-buffer to inspect server messages and M-x eglot-reconnect to reconnect. Project toolchains and dependencies must be compatible with their servers. Python tests require pytest in the project environment. Ruby tests default to bundle exec rake test. Customize the Ruby, Haskell or V test command with the corresponding my-emacs-*-test-command variable. Lean has no infoview integration yet. Blood has no language server integration yet. V uses the .v extension when its layer is enabled, which can conflict with other languages using that extension.

## Home Manager

Import inputs.my-emacs.homeManagerModules.default and configure

~~~nix
programs.my-emacs = {
  enable = true;
  layers = [ "git" "nix" "rust" "python" "lua" "javascript" "typescript" "v" ];
};
~~~

The module installs my-emacs using the consuming Home Manager configuration's pkgs. To use the exact standalone pin, build the flake's default package instead.

## Extend and verify

Add layers to nix/layers.nix and their Lisp files to emacs/layers/. Shared features live in emacs/features/. The flake exports lib.mkMyEmacs { inherit pkgs; layers = [ "git" "rust" ]; } for custom profiles.

~~~sh
nix flake check
~~~

Checks build the default, minimal and development profiles, compile and exercise all language layers, build the pinned Blood and VLS tools, verify font selection and the nib LSP handshake, and run ERT tests for leader bindings, file detection, server registration and configuration. The all-language Lisp smoke test omits language toolchain builds. Graphical startup, live language servers, debugging and terminal interaction need a local session.
