let
  hosts = [
    "dioxygen"
    "mars"
    "saturn"
    "mercury"
  ];
  mkAttr = host: {
    name = "yokley@${host}";
    value = {
      pkgs,
      lib,
      ...
    }: {
      programs.ghostty = {
        enable = true;
        package = lib.mkForce (
          if pkgs.stdenv.hostPlatform.isDarwin
          then pkgs.ghostty-bin
          else pkgs.ghostty
        );
      };
    };
  };
in {
  flake.modules.homeManager =
    {
      common = {
        pkgs,
        lib,
        ...
      }: {
        programs.ghostty = {
          package = pkgs.ghostty-bin;
          enableZshIntegration = true;
          settings = {
            keybind = [
              "ctrl+t=new_tab"
            ];
            font-family = "Hack Nerd Font Mono";
            window-title-font-family = "Hack Nerd Font Mono";
            font-size = 16;
            background = "#000000";
            foreground = "#ffffff";
            bold-color = "bright";
            palette = [
              "0=#000000"
              "1=#ff5555"
              "2=#55ff55"
              "3=#ffff55"
              "4=#5555ff"
              "5=#ff55ff"
              "6=#55ffff"
              "7=#bbbbbb"
              "8=#545454"
              "9=#ff5555"
              "10=#55ff55"
              "11=#ffff55"
              "12=#5555ff"
              "13=#ff55ff"
              "14=#55ffff"
              "15=#ffffff"
            ];
            shell-integration-features = lib.concatStringsSep "," [
              "no-cursor"
              "no-title"
              "ssh-terminfo"
            ];
            mouse-hide-while-typing = true;
            notify-on-command-finish = "unfocused";
            notify-on-command-finish-action = lib.concatStringsSep "," [
              "no-bell"
              "notify"
            ];
            notify-on-command-finish-after = "5s";
            working-directory = "home";
            window-inherit-working-directory = false;
          };
        };

        programs.zsh.initContent = lib.mkAfter ''
          if [[ "$TERM_PROGRAM" == ghostty ]]; then
            printf '\033]2;👻\007'
          fi
        '';
      };
    }
    // builtins.listToAttrs (map mkAttr hosts);
}
