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

      home.file = {
        ".gemini/config/AGENTS.md".source = ./_files/AGENTS.md;
        ".omp/agent/AGENTS.md".source = ./_files/AGENTS.md;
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
