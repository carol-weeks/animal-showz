# nix-build: builds Animal Showz for Linux from AnimalShowz-Linux.tar.gz
# in this folder if it is here, otherwise from the GitHub release.
{ pkgs ? import <nixpkgs> {} }:
let local = ./AnimalShowz-Linux.tar.gz;
in pkgs.callPackage ./sona/package.nix {
  bundle = if builtins.pathExists local then local else null;
}
