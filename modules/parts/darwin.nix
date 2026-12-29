{
  flake.modules = {
    darwin.common = {username, ...}: {
      nixpkgs.config.allowBroken = true;
      homebrew.brews = ["alerter"];

      # Disable documentation to avoid nixos-render-docs compatibility
      # issues (--toc-depth removed in latest nixpkgs, nix-darwin#718).
      documentation.enable = false;

      # Also disable darwin-uninstaller, since it creates a separate
      # nix-darwin evaluation that still builds docs (--toc-depth error).
      system.tools.darwin-uninstaller.enable = false;

      # Bootout all home-manager LaunchAgents before home-manager's activation
      # tries to re-bootstrap them. Home-manager only sleeps 1s between bootout
      # and bootstrap, which isn't enough for services with slow teardown
      # (syncthing, etc.), causing "I/O error (code 5)". We give them 5s.
      system.activationScripts.preHomeManagerLaunchAgents = {
        deps = ["std"];
        text = ''
          USER_ID=$(id -u "${username}")
          /bin/launchctl list "gui/$USER_ID" 2>/dev/null \
            | awk '/org\.nix-community\.home\./ {print $3}' \
            | while read -r agent; do
                /bin/launchctl bootout "gui/$USER_ID/$agent" 2>/dev/null || true
              done
          sleep 5
        '';
      };

      programs.zsh.enable = true;
      ids.gids.nixbld = 30000;

      users.users.${username} = {
        home = "/Users/${username}";
        uid = 501;
      };

      nix = {
        linux-builder = {
          enable = true;
          config.virtualisation.darwin-builder.memorySize = 6144;
        };
        distributedBuilds = true;
        gc = {
          automatic = true;
          options = "--delete-older-than 7d";
        };
        settings = {
          trusted-users = [
            "root"
            "${username}"
            "@admin"
          ];
          download-buffer-size = 524288000;
          experimental-features = ["nix-command" "flakes"];
          auto-optimise-store = true;
        };
      };
      security.pam.services.sudo_local.touchIdAuth = true;
    };

    homeManager.darwin = {
      config,
      username,
      ...
    }: {
      home.homeDirectory = "/Users/${username}";

      # nix.conf includes need literal paths, not agenix's Darwin shell expression.
      # Keep decrypted generations in the default macOS temporary directory.
      age.secretsDir = "${config.home.homeDirectory}/.agenix";

      nixpkgs = {
        overlays = [
          (final: prev: let
            # Apple's uintptr_t and uint64_t have the same width but different
            # underlying types. Allow Zig's generated bootstrap C to compile.
            fixZigBootstrap = zig:
              zig.overrideAttrs (old: {
                env =
                  old.env
                  // {
                    NIX_CFLAGS_COMPILE = "-Wno-error=incompatible-pointer-types -fno-strict-aliasing";
                  };
              });
          in {
            direnv = prev.direnv.overrideAttrs (_: {
              doCheck = false;
            });
            zig_0_15 = fixZigBootstrap prev.zig_0_15;
            zig_0_16 = fixZigBootstrap prev.zig_0_16;
          })
        ];
        config = {
          allowBroken = true;
          allowUnfree = true;
          allowUnfreePredicate = pkg: true;
        };
      };

      services.home-manager.autoUpgrade.enable = false;
    };
  };
}
