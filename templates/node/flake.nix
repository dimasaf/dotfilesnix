{
  description = "Node.js development environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f {
            pkgs = import nixpkgs { inherit system; };
          }
        );
    in
    {
      devShells = forAllSystems (
        { pkgs }:
        let
          # Switch version: nodejs_20, nodejs_22, nodejs_24
          nodePkg = pkgs.nodejs_24;
        in
        {
          default = pkgs.mkShellNoCC {
            packages = [
              nodePkg
              pkgs.pnpm
              pkgs.corepack
            ];
          };
        }
      );
    };
}
