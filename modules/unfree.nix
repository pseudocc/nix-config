# vim: et:ts=2:sw=2
{ config, lib, pkgs, flakes, ... }:
let
  allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) config.zsetup.unfree;
in {
  options.zsetup.unfree = lib.mkOption {
    type = with lib.types; listOf str;
    default = [ ];
    example = [ "steam" "vault" ];
    description = "List of unfree packages to allow.";
  };

  config.nixpkgs = {
    config = { inherit allowUnfreePredicate; };
    overlays = [
      (final: prev: let
        unstable = import flakes.nixpkgs-unstable {
          inherit (pkgs.stdenv.hostPlatform) system;
          config = { inherit allowUnfreePredicate; };
        };
      in {
        inherit (unstable)
          qq
          discord
          steam
          steam-original
          steam-unwrapped
          steam-run;
      })
    ];
  };
}
