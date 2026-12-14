_: {
  perSystem =
    { pkgs, ... }:
    {
      devShells.default = pkgs.mkShellNoCC {
        packages = with pkgs; [
          nixd
          nixfmt
          statix
          deadnix
        ];
      };
    };
}
