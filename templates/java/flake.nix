{
  description = "Java development environment";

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
          # Switch version: jdk17, jdk21, jdk25
          jdkPkg = pkgs.jdk21;
        in
        {
          default = pkgs.mkShellNoCC {
            packages = [
              jdkPkg
              pkgs.maven
              pkgs.gradle
            ];

            JAVA_HOME = "${jdkPkg}";
          };
        }
      );
    };
}
