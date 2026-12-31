{ pkgs }:
{
  nib = pkgs.callPackage "${(import ../.tack).nib}/nix/package.nix" { };
  blood = pkgs.callPackage ../packages/blood.nix { };
  vls = import ../packages/vls.nix { inherit pkgs; };
}
