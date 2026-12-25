{ inputs, ... }:
{
  flake.modules.homeManager.dev =
    { config, pkgs, ... }:
    let
      llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
      ompFiles = ./_files/omp/agent;
    in
    {
      home.packages = with llmAgents; [
        agent-browser
        antigravity-cli
        omp
        rtk
        skills
      ];

      # OMP writes local preferences to config.yml, so keep the Nix overlay separate.
      home.sessionVariables.PI_CONFIG_FILES = "${config.home.homeDirectory}/.omp/agent/home-manager.yml";

      home.file = {
        ".gemini/config/AGENTS.md".source = ./_files/AGENTS.md;
        ".omp/agent/AGENTS.md".source = ./_files/AGENTS.md;
        ".omp/agent/home-manager.yml".source = ompFiles + "/config.yml";
        ".omp/agent/mcp.json".source = ompFiles + "/mcp.json";
        ".omp/agent/extensions" = {
          source = ompFiles + "/extensions";
          recursive = true;
        };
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
