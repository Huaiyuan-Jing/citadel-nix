{
  description = "Citadel ebook library manager, packaged from upstream's release builds";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {
    self,
    nixpkgs,
  }: let
    # Upstream publishes Linux builds for x86_64 only.
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    packages.${system} = {
      citadel = pkgs.callPackage ./package.nix {};
      default = self.packages.${system}.citadel;
    };

    overlays.default = final: _prev: {
      citadel = final.callPackage ./package.nix {};
    };

    apps.${system}.update = {
      type = "app";
      program = pkgs.lib.getExe (pkgs.writeShellApplication {
        name = "update-citadel";
        runtimeInputs = [pkgs.coreutils pkgs.curl pkgs.jq];
        text = builtins.readFile ./update.sh;
      });
      meta.description = "Point source.json at upstream's latest stable release";
    };
  };
}
