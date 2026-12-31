{ pkgs }:
{
  blood = pkgs.callPackage ../packages/blood.nix { };
  vls = import ../packages/vls.nix { inherit pkgs; };
}
