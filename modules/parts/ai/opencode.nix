{lib, ...}: {
  flake.modules.homeManager = let
    agentDefaults = {
      orchestrator = {
        skills = ["*"];
        mcps = ["*" "!context7"];
      };
      oracle = {
        skills = ["simplify"];
        mcps = [];
      };
      council = {
        variant = "high";
        skills = [];
        mcps = [];
      };
      librarian = {
        skills = [];
        mcps = ["websearch" "context7" "grep_app"];
      };
      explorer = {
        skills = [];
        mcps = [];
      };
      designer = {
        variant = "medium";
        skills = [];
        mcps = [];
      };
      fixer = {
        skills = [];
        mcps = [];
      };
    };
    mkPreset = presetConfigs: lib.mapAttrs (name: config: agentDefaults.${name} // config) presetConfigs;
    mkPresetOverride = {
      preset,
      disabled_mcps ? [],
    }: {
      home.file.".config/opencode/oh-my-opencode-slim.json" = lib.mkForce {
        text = builtins.toJSON (oh_my_opencode_slim
          // {
            inherit preset disabled_mcps;
          });
      };
    };

    oh_my_opencode_slim = {
      autoUpdate = false;
      preset = "opencode-zen";
      presets = {
        openai = mkPreset {
          orchestrator = {
            model = "openai/gpt-6.2-sol";
            variant = "high";
          };
          oracle = {
            model = "openai/gpt-6.2-sol";
            variant = "high";
          };
          librarian = {
            model = "openai/gpt-6-luna";
            variant = "low";
          };
          explorer = {
            model = "openai/gpt-6-luna";
            variant = "low";
          };
          designer.model = "openai/gpt-6-luna";
          fixer = {
            model = "openai/gpt-6-luna";
            variant = "high";
          };
          council.model = "openai/gpt-6.2-sol";
        };
        opencode-zen = mkPreset {
          orchestrator = {
            model = "opencode/glm-5.2";
            variant = "max";
          };
          oracle = {
            model = "opencode/glm-5.2";
          };
          librarian = {
            model = "opencode/deepseek-v4-flash";
          };
          explorer = {
            model = "opencode/deepseek-v4-flash";
          };
          designer = {
            model = "opencode/glm-5.2";
          };
          fixer = {
            model = "opencode/deepseek-v4-pro";
          };
          council = {
            model = "opencode/glm-5.2";
          };
        };
        opencode-free = mkPreset {
          orchestrator = {model = "opencode/mimo-v2.5-free";};
          oracle = {
            model = "opencode/nemotron-3-ultra-free";
            variant = "max";
          };
          librarian = {model = "opencode/mimo-v2.5-free";};
          explorer = {model = "opencode/ling-3.0-flash-fin-free";};
          designer = {model = "opencode/muse-spark-1.2-contributor-free";};
          fixer = {
            model = "opencode/nemotron-3.5-lightning-free";
            variant = "high";
          };
          council = {model = "opencode/mimo-v2.5-free";};
        };
      };
    };
  in {
    opencode = {
      pkgs,
      inputs,
      config,
      username,
      ...
    }: let
      system = pkgs.stdenv.hostPlatform.system;
      bun2nix = inputs.bun2nix;
      # The cache builder uses Bun2nix's own flake outputs, even in its overlay.
      bun2nixInputs =
        bun2nix.inputs
        // {
          nixpkgs =
            bun2nix.inputs.nixpkgs
            // {legacyPackages = bun2nix.inputs.nixpkgs.legacyPackages // {${system} = pkgs;};};
        };
      bun2nixDarwin =
        (import "${bun2nix}/flake.nix").outputs (bun2nixInputs
          // {self = bun2nix // bun2nixDarwin // {inputs = bun2nixInputs;};});
      bun2nix-lib =
        if pkgs.stdenv.hostPlatform.isDarwin
        then bun2nixDarwin.packages.${system}.default
        else bun2nix.packages.${system}.default;
      opencode_base_package =
        if pkgs.stdenv.hostPlatform.isLinux
        then
          pkgs.opencode.overrideAttrs (old: {
            # Patching Bun's compiled ELF with DT_NEEDED makes it crash.
            postFixup =
              (old.postFixup or "")
              + ''
                wrapProgram "$out/bin/opencode" --prefix LD_PRELOAD : "${pkgs.stdenv.cc.cc.lib}/lib/libstdc++.so.6"
              '';
          })
        else pkgs.opencode;
      npm_deps = bun2nix-lib.mkDerivation {
        packageJson = ./package.json;
        src = ./.;

        bunDeps = bun2nix-lib.fetchBunDeps {
          bunNix = ./_bun.nix;
        };

        module = "package.json";
        dontUseBunBuild = true;
        dontRunLifecycleScripts = true;
        installPhase = ''
          runHook preInstall
          cp -R node_modules "$out"
          runHook postInstall
        '';
      };
      plugin_adapters = pkgs.runCommand "opencode-plugin-adapters" {} ''
        mkdir -p "$out/oh-my-opencode-slim" "$out/opencode-skill-creator"
        printf '%s\n' 'export { default } from "${npm_deps}/oh-my-opencode-slim/dist/server/index.js";' > "$out/oh-my-opencode-slim/server.js"
        printf '%s\n' 'export { default } from "${npm_deps}/oh-my-opencode-slim/dist/tui2.js";' > "$out/oh-my-opencode-slim/tui.js"
        printf '%s\n' 'export { default } from "${npm_deps}/opencode-skill-creator/dist/skill-creator.js";' > "$out/opencode-skill-creator/server.js"
      '';
    in {
      _module.args.opencode_npm_deps = npm_deps;
      _module.args.opencode_base_package = opencode_base_package;

      imports = [
        inputs.self.modules.homeManager.gitoc
        inputs.self.modules.homeManager.jitoc
      ];
      programs = {
        opencode = {
          enable = true;
          package = opencode_base_package;
          context = builtins.readFile "${inputs.caveman}/plugins/caveman/skills/caveman/SKILL.md";
          commands = {
            commit = ./commands/conventional-commit-ai-prompt.md;
            review = ./commands/review_code.md;
          };
          skills = {
            # stacked-jj-prs = ./stacked-jj-prs.md;
            dev-incremental-implementation = ./skills/dev-incremental-implementation/SKILL.md;
            jujutsu-skill = ./skills/jujutsu-skill/SKILL.md;
            tangled-skill = ./skills/tangled-workflows;
          };
          settings = {
            "$schema" = "https://opencode.ai/config.json";
            autoupdate = false;
            provider = {
              openai = {
                options = {
                  timeout = 600000;
                  headerTimeout = 600000;
                };
              };
            };
            model = "openai/gpt-6.2-sol";
            small_model = "openai/gpt-6-luna";
            agent = {
              explore.disable = true;
              general.disable = true;
            };
            plugins = [
              "${plugin_adapters}/oh-my-opencode-slim"
              "${plugin_adapters}/opencode-skill-creator"
              "opencode-mem@2.29.0"
              "@mohak34/opencode-notifier@1.1.0"
            ];
            permission = {
              external_directory = {
                "/nix/store/**" = "allow";
                "/tmp/**" = "allow";
                "${config.home.homeDirectory}/.config/opencode/**" = "allow";
                "${config.home.homeDirectory}/.local/share/opencode/**" = "allow";
                "/etc/profiles/per-user/${username}/share/**" = "allow";
              };
            };
            lsp = true;
            mcp = {
              servers = {
                "mv-mcp" = {
                  type = "remote";
                  url = "http://127.0.0.1:8089/mcp";
                  disabled = true;
                };
              };
            };
          };
        };
      };

      # Uncomment the following to enable Opencode Zen
      # programs.opencode.settings.provider.opencode.options = {
      #   apiKey = "{file:${config.age.secrets.opencode-zen.path}}";
      #   baseUrl = "https://opencode.ai/zen/v1";
      #   timeout = 600000;
      #   headerTimeout = 600000;
      # };
      # age.secrets = {
      #   opencode-zen = {
      #     file = ../_secrets/opencode_zen.age;
      #   };
      # };

      home = {
        # Legacy flag retained pending confirmation of its behavior on OpenCode v2.
        sessionVariables.OPENCODE_EXPERIMENTAL_BACKGROUND_SUBAGENTS = "true";
        file = {
          ".config/opencode/oh-my-opencode-slim.json" = {
            text = builtins.toJSON oh_my_opencode_slim;
          };
          ".config/opencode/kdco-notify.json" = {
            text = builtins.toJSON {timeout = 10;};
          };
          ".config/opencode/opencode-mem.jsonc" = {
            text = builtins.toJSON {
              opencodeProvider = "openai";
              opencodeModel = "gpt-6-luna";
              autoUpdate = false;
              webServerEnabled = true;
              webServerHost = "127.0.0.1";
            };
          };
          ".config/opencode/node_modules" = {
            source = npm_deps;
            recursive = true;
          };
        };

        packages =
          (with pkgs; [
            glow
            nixd
          ])
          ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [pkgs.libnotify];

        shellAliases = {
          review = "opencode --command review run | if [ -t 1 ]; then glow --tui -; else cat; fi";
        };
      };
    };

    "yokley@mars" = mkPresetOverride {preset = "openai";};
    "yokley@dioxygen" = mkPresetOverride {preset = "openai";};
    "yokley@saturn" = mkPresetOverride {
      preset = "openai";
      disabled_mcps = [
        "websearch"
        "grep_app"
        "context7"
        "gh_grep"
      ];
    };
  };
}
