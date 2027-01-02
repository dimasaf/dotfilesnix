_: {
  flake.modules.homeManager.dev =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        basedpyright
        bash-language-server
        bun
        ffmpeg
        gcc
        gnumake
        go
        gopls
        nixd
        nixfmt
        nodejs
        python3
        ruff
        shellcheck
        shfmt
        sqlite
        typescript
        typescript-language-server
        unzip
        uv
        vscode-langservers-extracted
        yaml-language-server
        zip
      ];
    };
}
