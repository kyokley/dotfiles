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
          settings = {
            background = "#000000";
            foreground = "#bbbbbb";
            bold-color = "bright";
            # Match iTerm2's Yokley profile so indexed prompt colors agree.
            palette = [
              "0=#000000"
              "1=#bb0000"
              "2=#00bb00"
              "3=#bbbb00"
              "4=#0000bb"
              "5=#bb00bb"
              "6=#00bbbb"
              "7=#bbbbbb"
              "8=#555555"
              "9=#ff5555"
              "10=#55ff55"
              "11=#ffff55"
              "12=#5555ff"
              "13=#ff55ff"
              "14=#55ffff"
              "15=#ffffff"
            ];
            shell-integration-features = "no-cursor";
            mouse-hide-while-typing = true;
            notify-on-command-finish = "unfocused";
            notify-on-command-finish-action = "no-bell,notify";
            notify-on-command-finish-after = "5s";
          };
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
