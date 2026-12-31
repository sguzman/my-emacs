{
  description = "A Space-led, Nix-native Emacs distribution";

  # The package source is pinned by .tack/pins.lock.json.
  outputs = { self, ... }:
    let
      system = "x86_64-linux";
      pins = import ./.tack;
      pkgs = import pins.nixpkgs { inherit system; };
      mkMyEmacs = import ./nix/mk-emacs.nix;
      languageTools = import ./nix/language-tools.nix { inherit pkgs; };
      defaultLayers = import ./nix/default-layers.nix;
      allLayers = defaultLayers ++ [ "ruby" "cpp" "haskell" "lean" "blood" ];
      minimal = mkMyEmacs { inherit pkgs; layers = [ "git" ]; };
      base = mkMyEmacs { inherit pkgs; };
      development = mkMyEmacs { inherit pkgs; layers = [ "git" "nix" "rust" "python" ]; };
      languages = mkMyEmacs { inherit pkgs; layers = allLayers; };
      languageSmoke = mkMyEmacs { inherit pkgs; layers = allLayers; includeTools = false; };
      smoke = package: expected: skipTools: pkgs.runCommand "my-emacs-smoke" {
        nativeBuildInputs = [ package ] ++ pkgs.lib.optionals skipTools [ pkgs.git ];
      } ''
        export HOME="$TMPDIR/home"
        export XDG_STATE_HOME="$TMPDIR/state"
        export MY_EMACS_DISABLE_NATIVE_COMP=1
        export MY_EMACS_TEST_LAYERS="${expected}"
        export MY_EMACS_SKIP_LANGUAGE_TOOLS="${if skipTools then "1" else "0"}"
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
        inherit development languages;
        inherit (languageTools) nib blood vls;
        inherit (pkgs) tack rom;
      };
      apps.${system}.build = {
        type = "app";
        program = "${build}/bin/my-emacs-build";
      };
      checks.${system} = {
        fonts = (import ./nix/fonts.nix { inherit pkgs; }).check;
        base = smoke base (pkgs.lib.concatStringsSep " " defaultLayers) false;
        minimal = smoke minimal "git" false;
        development = smoke development "git nix rust python" false;
        # Exercise all Lisp layers without building every language toolchain.
        languages = smoke languageSmoke (pkgs.lib.concatStringsSep " " allLayers) true;
        nib-lsp = pkgs.runCommand "my-emacs-nib-lsp-check" {
          nativeBuildInputs = [ languageTools.nib pkgs.python3 pkgs.nix ];
        } ''
          nib --version
          python3 ${./tests/nib-lsp.py} ${languageTools.nib}/bin/nib
          touch "$out"
        '';
        language-tools = pkgs.runCommand "my-emacs-language-tools" {
          nativeBuildInputs = [ languageTools.blood languageTools.vls ];
        } ''
          test -x ${languageTools.blood}/bin/blood
          test -x ${languageTools.vls}/bin/vls
          touch "$out"
        '';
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
