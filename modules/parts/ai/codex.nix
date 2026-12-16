{
  flake.modules.homeManager = {
    codex = {pkgs, inputs, ...}: {
      home.packages = [
        inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex
      ];
    };
  };
}
