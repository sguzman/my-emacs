{
  description = "A modular, Nix-native Emacs distribution";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      mkMyEmacs = import ./nix/mk-emacs.nix;
      base = mkMyEmacs { inherit pkgs; };
      development = mkMyEmacs { inherit pkgs; layers = [ "git" "nix" "rust" ]; };
      smoke = package: expected: pkgs.runCommand "my-emacs-smoke" {
        nativeBuildInputs = [ package ];
      } ''
        export HOME="$TMPDIR/home"
        export XDG_STATE_HOME="$TMPDIR/state"
        export MY_EMACS_TEST_LAYERS="${expected}"
        mkdir -p "$HOME"
        my-emacs --batch -l ${./tests/smoke.el} -f ert-run-tests-batch-and-exit
        touch "$out"
      '';
    in {
      lib = { inherit mkMyEmacs; };
      homeManagerModules.default = import ./nix/home-manager.nix;

      packages.${system} = {
        default = base;
        inherit development;
      };
      checks.${system} = {
        base = smoke base "";
        development = smoke development "git nix rust";
      };
      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.git pkgs.nixfmt ];
      };
    };
}
