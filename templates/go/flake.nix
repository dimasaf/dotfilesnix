{
  description = "Go development environment";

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
          # Switch version: go_1_23, go_1_24, go
          goPkg = pkgs.go;
        in
        {
          default = pkgs.mkShellNoCC {
            packages = [
              goPkg
              pkgs.gopls
              pkgs.gotools
              pkgs.golangci-lint
            ];
          };
        }
      );
    };
}
