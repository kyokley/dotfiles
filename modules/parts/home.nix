{
  flake.modules.homeManager = {
    common = {
      pkgs,
      lib,
      username,
      inputs,
      config,
      ...
    }: let
      # Home Manager needs a bit of information about you and the paths it should
      # manage.
      homeDirectory = "/home/${username}";
    in {
      age.secrets.github.file = ./_secrets/github.age;
      nix = {
        package = lib.mkDefault pkgs.nix;
        settings = {
          experimental-features = ["nix-command" "flakes"];
        };
        nixPath = ["nixpkgs=${inputs.nixpkgs}"];
        extraOptions = ''
          !include ${config.age.secrets.github.path}
        '';
      };

      nixpkgs = {
        overlays = [
          (final: prev: {
            libreoffice = prev.libreoffice.overrideAttrs (_: {
              doCheck = false;
            });
          })
        ];
        config.allowUnfreePredicate = pkg:
          builtins.elem (lib.getName pkg) [
            # Add additional package names here
            "github-copilot-cli"
            "steam"
            "steam-unwrapped"
            "obsidian"
            "sysc-greet"
            "snes9x-gtk"
          ];
      };

      home = {
        sessionVariables = {
          NIXPKGS_ALLOW_UNFREE = 1;
          PYTHONDONTWRITEBYTECODE = 1;
        };

        inherit username;
        homeDirectory = lib.mkDefault homeDirectory;

        packages = [
          pkgs.fd
          pkgs.fzf
          pkgs.unzip
          pkgs.zsh
          pkgs.nix
          pkgs.nix-search-cli
          pkgs.lftp
          pkgs.home-manager
          pkgs.python3Packages.python
          pkgs.uv
          pkgs.openssh
        ];

        shellAliases = {
          home-manager-switch = lib.mkDefault "nh home switch";
          ls = "ls --color=auto";
        };
      };

      programs = {
        home-manager.enable = false;
        nh = {
          enable = true;
          clean = {
            enable = true;
            dates = "weekly";
          };
          flake = lib.mkDefault "${config.home.homeDirectory}/dotfiles";
        };
        zoxide = {
          enable = true;
          enableZshIntegration = true;
          options = [
            "--cmd cd"
          ];
        };
      };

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
