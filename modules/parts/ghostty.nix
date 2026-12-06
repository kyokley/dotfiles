let
  hosts = [
    "dioxygen"
    "mars"
    "saturn"
    "mercury"
  ];
  mkAttr = host: {
    name = "yokley@${host}";
    value = {pkgs, lib, ...}: {
      programs.ghostty = {
        enable = true;
        package = lib.mkForce (if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty);
      };
    };
  };
in
{
  flake.modules.homeManager = {
    common = {pkgs, ...}: {
      programs.ghostty = {
        package = pkgs.ghostty-bin;
        enableZshIntegration = true;
        settings = {
          font-family = "Hack Nerd Font Mono";
          font-size = 16;
          background = "#000000";
          foreground = "#bbbbbb";
          bold-color = "bright";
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
  } // builtins.listToAttrs (map mkAttr hosts);
}
