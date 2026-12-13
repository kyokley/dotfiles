{inputs, ...}: {
  flake.modules.homeManager."yokley@jupiter" = {
    pkgs,
    lib,
    username,
    nixvim-output,
    ...
  }: let
    homeDir = "/home/${username}";
  in {
    imports = with inputs.self.modules.homeManager; [
      distributedBuilds
      systemd-services
    ];

    home.packages = [
      pkgs.pass
      pkgs.borgbackup
      pkgs.borgmatic
      pkgs.secretspec
      inputs.nixvim.packages.${pkgs.stdenv.hostPlatform.system}.${nixvim-output}
    ];

    systemd = {
      user.services = {
        mediawaiter-daily-tasks = {
          Unit.Description = "Run tasks daily";
          Service = {
            Type = "oneshot";
            ExecStart = toString (
              pkgs.writeShellScript "mediawaiter-daily-tasks" ''
                ${pkgs.rsync}/bin/rsync -av --rsh=ssh --delete ${username}@almagest.dyndns.org:/home/${username}/workspace/MediaViewerProd/backups /home/${username}/db_backups 2>&1 > /home/${username}/db_backup.log
              ''
            );
          };
        };
      };

      user.timers = {
        mediawaiter-daily-tasks = {
          Unit = {
            Description = "Run tasks daily";
            After = ["network.target"];
          };
          Timer = {
            OnCalendar = "daily";
            RandomizedDelaySec = 14400;
            Persistent = true;
            Unit = "mediawaiter-daily-tasks.service";
          };
          Install.WantedBy = ["timers.target"];
        };
      };
    };

    programs = {
      zsh.prezto.extraConfig = lib.mkAfter ''
        function mc-run() {
            cd ${homeDir}/workspace/MediaConverterProd
            nix run .#run
            cd -
        }
      '';
      ssh.enable = true;
    };

    nix.settings.build-dir = "/var/tmp";

    home.stateVersion = "23.11"; # Please read the comment before changing.
  };
}
