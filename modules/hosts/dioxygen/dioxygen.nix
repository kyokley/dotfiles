{constants, ...}: {
  flake.modules = {
    homeManager."yokley@dioxygen" = {inputs, pkgs, ...}: {
      imports = with inputs.self.modules.homeManager; [
        dev
        opencode
        syncthing
        obsidian
        cachix
      ];

      home = {
        stateVersion = "24.05";
      };

      programs = {
        git.settings.alias = {
          select = ''!echo "$(git branch | awk '{print $NF}')" "\n" "$(git branch -r | grep -v HEAD | awk '{print $NF}' | sed -E 's!^[^/]+/!!')" | sort -u | choose | xargs -r git switch'';
        };

        ssh = {
          enable = true;
          enableDefaultConfig = false;
          settings = {
            "Host saturn" = {
              HostName = constants.saturn-ip;
              Port = 10101;
            };
            "Host saturn-wifi" = {
              HostName = constants.saturn-wifi-ip;
              Port = 10101;
            };
          };
        };

        ghostty = {
          enable = true;
          package = pkgs.ghostty-bin;
          enableZshIntegration = true;
          settings.background = "#000000";
        };
      };
    };

    darwin.dioxygen = {
      system.stateVersion = 7;
      networking.hostName = "dioxygen";

      nix.settings = {
        extra-substituters = [
          "https://horus.cachix.org"
        ];
        extra-trusted-public-keys = [
          "horus.cachix.org-1:YZ4tQYAoKH+zkKbD4aqFcMHgZxIM7Uo4dPEfwUrubT4="
          "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
        ];
      };
    };
  };
}
