# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.eight-bit-rpg-creator;
in
{
  options.programs.eight-bit-rpg-creator = {
    enable = lib.mkEnableOption "8-Bit RPG Creator (2014), with Wine. The game itself is added afterwards, with `eight-bit-rpg-creator install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/EightBitRPGCreator";
      description = "The folder the game and your progress are kept in. null means ~/.local/share/eight-bit-rpg-creator.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.eight-bit-rpg-creator) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
