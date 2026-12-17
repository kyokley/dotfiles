let
  skills_set = {
    dev-incremental-implementation = ./skills/dev-incremental-implementation/SKILL.md;
    jujutsu-skill = ./skills/jujutsu-skill/SKILL.md;
    tangled-skill = ./skills/tangled-workflows;
  };
  names = builtins.attrNames skills_set;
  skills_paths =
    map (skill_name: {
      name = ".codex/skills/${skill_name}";
      value = {source = skills_set.${skill_name};};
    })
    names;
in {
  flake.modules.homeManager = {
    codex = {
      pkgs,
      inputs,
      ...
    }: {
      home = {
        packages = [
          inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex
        ];

        file = builtins.listToAttrs skills_paths;
      };
    };
  };
}
