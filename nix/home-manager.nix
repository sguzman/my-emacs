{ config, lib, pkgs, ... }:
let
  cfg = config.programs.my-emacs;
  names = builtins.attrNames (import ./layers.nix { inherit pkgs; });
in {
  options.programs.my-emacs = {
    enable = lib.mkEnableOption "my-emacs";
    layers = lib.mkOption {
      type = lib.types.listOf (lib.types.enum names);
      default = import ./default-layers.nix;
      description = "My-emacs layers, loaded in the given order.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ (import ./mk-emacs.nix { inherit pkgs; inherit (cfg) layers; }) ];
  };
}
