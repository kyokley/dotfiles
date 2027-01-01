{
  flake.modules.homeManager."yokley@mars" = {
    pkgs,
    config,
    ...
  }: let
    gameDir = "${config.home.homeDirectory}/Games";
    n64 = pkgs.writeShellApplication {
      name = "n64";
      text = ''
        exec ${pkgs.mupen64plus}/bin/mupen64plus --datadir "${config.home.homeDirectory}/.local/share/mupen64plus/data" "$@"
      '';
    };
    snes = pkgs.writeShellApplication {
      name = "snes";
      text = ''
        exec ${pkgs.snes9x-gtk}/bin/snes9x-gtk "$@"
      '';
    };
    mkN64Game = attrs: (pkgs.writeShellApplication {
      inherit (attrs) name;
      text = ''
        ${n64}/bin/n64 --fullscreen "$@" ${attrs.rom}
      '';
    });
    mkSnesGame = attrs: (pkgs.writeShellApplication {
      inherit (attrs) name;
      text = ''
        ${snes}/bin/snes ${attrs.rom}
      '';
    });
  in {
    home = {
      packages = with pkgs;
        [
          n64
          steam
          mupen64plus
          snes9x-gtk
          snes
        ]
        ++ (map mkN64Game [
          {
            name = "goldeneye";
            rom = "${gameDir}/goldeneye-007/007.v64";
          }
          {
            name = "starfox";
            rom = "${gameDir}/N64/Starfox_64/starfox.v64";
          }
          {
            name = "tetrisphere";
            rom = "${gameDir}/tetrisphere/Tetris.v64";
          }
          {
            name = "hockey";
            rom = "${gameDir}/wayne-gretzkys-3d-hockey/hockey.v64";
          }
          {
            name = "wcw";
            rom = "${gameDir}/wcwnwo-revenge/wcw.V64";
          }
          {
            name = "zelda";
            rom = "${gameDir}/N64/Legend_of_Zelda-Ocarina_of_Time/zelda.rom";
          }
        ])
        ++ (map mkSnesGame [
          {
            name = "gundam";
            rom = "${gameDir}/gundam.wing/gundam.smc";
          }
          {
            name = "ffight";
            rom = "'${gameDir}/final-fight/Final Fight (U).smc'";
          }
          {
            name = "tmnt";
            rom = "'${gameDir}/Teenage Mutant Ninja Turtles 4 - Turtles in Time (U)(5763).smc'";
          }
          {
            name = "mario";
            rom = "'${gameDir}/super-mario-world/Super Mario World (U).smc'";
          }
        ]);

      file = {
        ".config/mupen64plus/InputAutoCfg.ini" = {
          source = ./InputAutoCfg.ini;
        };
        ".config/mupen64plus/mupen64plus.cfg" = {
          source = ./mupen64plus.cfg;
        };
      };
    };
  };
}
