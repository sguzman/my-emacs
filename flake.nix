{
  description = "A Space-led, Nix-native Emacs distribution";

  # The package source is pinned by .tack/pins.lock.json.
  outputs = { self, ... }:
    let
      system = "x86_64-linux";
      pins = import ./.tack;
      pkgs = import pins.nixpkgs { inherit system; };
      mkMyEmacs = import ./nix/mk-emacs.nix;
      base = mkMyEmacs { inherit pkgs; };
      development = mkMyEmacs { inherit pkgs; layers = [ "git" "nix" "rust" "python" ]; };
      smoke = package: expected: pkgs.runCommand "my-emacs-smoke" {
        nativeBuildInputs = [ package ];
      } ''
        export HOME="$TMPDIR/home"
        export XDG_STATE_HOME="$TMPDIR/state"
        export MY_EMACS_DISABLE_NATIVE_COMP=1
        export MY_EMACS_TEST_LAYERS="${expected}"
        mkdir -p "$HOME"
        my-emacs --batch -l ${./tests/smoke.el} -f ert-run-tests-batch-and-exit
        touch "$out"
      '';
      build = pkgs.writeShellApplication {
        name = "my-emacs-build";
        runtimeInputs = [ pkgs.rom ];
        text = ''exec rom build .#default -- "$@"'';
      };
    in {
      lib = { inherit mkMyEmacs; };
      homeManagerModules.default = import ./nix/home-manager.nix;
      packages.${system} = {
        default = base;
        inherit development;
        inherit (pkgs) tack rom;
      };
      apps.${system}.build = {
        type = "app";
        program = "${build}/bin/my-emacs-build";
      };
      checks.${system} = {
        fonts = (import ./nix/fonts.nix { inherit pkgs; }).check;
        base = smoke base "git";
        development = smoke development "git nix rust python";
        tools = pkgs.runCommand "my-emacs-tools" {
          nativeBuildInputs = [ pkgs.tack pkgs.rom ];
        } ''
          tack --version
          rom --version
          touch "$out"
        '';
      };
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          tack rom git nixfmt fish starship mcfly mcfly-fzf fzf zoxide fd eza
        ];
        MCFLY_FUZZY = "2";
        MCFLY_KEY_SCHEME = "vim";
      };
    };
}
