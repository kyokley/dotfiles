{
  flake.modules = {
    nixos = {
      laptop = {pkgs, ...}: {
        services = {
          auto-cpufreq = {
            enable = true;
            settings = {
              battery = {
                governor = "powersave";
                turbo = "never";
                enable_thresholds = true;
                start_threshold = 50;
                stop_threshold = 80;
              };
              charger = {
                governor = "performance";
                turbo = "auto";
              };
            };
          };
          logind = {
            settings.Login = {
              HandleLidSwitch = "suspend";
              HandleLidSwitchDocked = "suspend";
              HandlePowerKey = "ignore";
              IdleAction = "suspend";
              IdleActionSec = "10m";
            };
          };
        };
        systemd.services.logind-ac-idle-inhibitor = {
          description = "Inhibit sleep on AC power with an external monitor connected";
          wantedBy = ["multi-user.target"];
          serviceConfig = {
            ExecStart = pkgs.writeShellScript "logind-ac-idle-inhibitor" ''
              ac_online() {
                for supply in /sys/class/power_supply/*; do
                  if [ -r "$supply/type" ] && [ "$(cat "$supply/type")" = "Mains" ] \
                    && [ -r "$supply/online" ] && [ "$(cat "$supply/online")" = "1" ]; then
                    return 0
                  fi
                done
                return 1
              }

              external_monitor_connected() {
                for status in /sys/class/drm/card*-*/status; do
                  case "$status" in
                    */card*-eDP-*|*/card*-LVDS-*|*/card*-DSI-*|*/card*-Writeback-*) continue ;;
                  esac
                  if [ -r "$status" ] && [ "$(<"$status")" = "connected" ]; then
                    return 0
                  fi
                done
                return 1
              }

              should_inhibit() {
                ac_online && external_monitor_connected
              }

              if [ "$1" = "--inhibit-watcher" ]; then
                while should_inhibit; do
                  ${pkgs.coreutils}/bin/sleep 5
                done
                exit 0
              fi

              while :; do
                if should_inhibit; then
                  ${pkgs.systemd}/bin/systemd-inhibit --what=sleep:handle-lid-switch --mode=block \
                    --who=logind-ac-idle-inhibitor \
                    --why="AC power and an external monitor are connected" \
                    "$0" --inhibit-watcher
                fi
                ${pkgs.coreutils}/bin/sleep 5
              done
            '';
            Restart = "always";
          };
        };
      };
    };

    homeManager.laptop = {
      pkgs,
      lib,
      ...
    }: {
      programs.noctalia.settings = {
        # Let Noctalia handle the built-in 5% and 2% critical warnings.
        battery.warning_threshold = lib.mkForce 5;
        hooks.battery_percentage_changed = toString (pkgs.writeShellScript "noctalia-battery-alerts" ''
          [[ "$NOCTALIA_BATTERY_STATE" == discharging ]] || exit 0

          for threshold in 75 50 25 10; do
            if (( NOCTALIA_BATTERY_PERCENT_PREVIOUS >= threshold && NOCTALIA_BATTERY_PERCENT < threshold )); then
              ${pkgs.libnotify}/bin/notify-send --app-name=Battery --icon=battery \
                "Battery below $threshold%" "Battery is at $NOCTALIA_BATTERY_PERCENT%."
            fi
          done
        '');
      };
    };
  };
}
