{ inputs, ... }:
{
  flake.modules.homeManager.dev =
    { lib, pkgs, ... }:
    let
      llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
      ompFiles = ./_files/omp/agent;
      # The agent CLI is bundled in Playwright Core, separate from the test runner.
      playwright-cli = pkgs.writeShellScriptBin "playwright-cli" ''
        export PLAYWRIGHT_BROWSERS_PATH="''${PLAYWRIGHT_BROWSERS_PATH:-${pkgs.playwright-driver.browsers-chromium}}"
        export PLAYWRIGHT_MCP_BROWSER="''${PLAYWRIGHT_MCP_BROWSER:-chromium}"
        exec ${lib.getExe pkgs.nodejs} ${pkgs.playwright-driver}/lib/tools/cli-client/cli.js "$@"
      '';
    in
    {
      home.packages = with llmAgents; [
        agent-browser
        antigravity-cli
        pkgs.context-mode
        omp
        plannotator
        playwright-cli
        rtk
        skills
      ];

      home.file = {
        ".gemini/config/AGENTS.md".source = ./_files/AGENTS.md;
        ".omp/agent/AGENTS.md".source = ./_files/AGENTS.md;
        ".omp/agent/mcp.json".text = builtins.toJSON {
          mcpServers.context-mode.command = lib.getExe pkgs.context-mode;
        };
        ".omp/agent/extensions/coord.ts".source = ompFiles + "/extensions/coord.ts";
        ".omp/agent/extensions/rtk.ts".source = ompFiles + "/extensions/rtk.ts";
        ".omp/agent/skills" = {
          source = ompFiles + "/skills";
          recursive = true;
        };
      };
    };

  flake.modules.darwin.base = {
    nix.settings = {
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };
  };

  flake.modules.nixos.base = {
    nix.settings = {
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };
  };
}
