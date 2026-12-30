{
  description = "8-Bit RPG Creator (2014), on today's Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        eight-bit-rpg-creator = pkgs.callPackage ./package.nix { };
        default = eight-bit-rpg-creator;
      });

      overlays.default = final: _prev: {
        eight-bit-rpg-creator = final.callPackage ./package.nix { };
      };

      # programs.eight-bit-rpg-creator.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./eight-bit-rpg-creator} ${./make-zip}
          touch $out
        '';
      });
    };
}
