_: {
  flake.modules.homeManager.dev =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        ffmpeg
        go
        bun
        nodejs
      ];
    };
}
