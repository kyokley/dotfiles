{inputs, ...}: {
  flake.modules.homeManager = {
    dev = {
      pkgs,
      lib,
      config,
      opencode_base_package,
      nixvim-output,
      ...
    }: let
      devenv =
        if pkgs.devenv.version == "2.4.0"
        then
          pkgs.devenv.override {
            nixVersions =
              pkgs.nixVersions
              // {
                # Devenv's Nix 2.35 source still uses the libgit2 1.x API.
                nixComponents_git = pkgs.nixVersions.nixComponents_git.overrideScope (_: _: {
                  inherit (pkgs) libgit2;
                });
              };
          }
        else pkgs.devenv;
      AGE_DIR = "${config.home.homeDirectory}/.config/age";
      AGE_IDENTITY_FILE = "${AGE_DIR}/plugin-identity.txt";
      AGE_KEYS_FILE = "${AGE_DIR}/keys.txt";
      init-age = pkgs.writeShellApplication {
        name = "init-age";
        text = ''
          mkdir -p "${AGE_DIR}"
          ${pkgs.age}/bin/age-keygen -pq -o "${AGE_KEYS_FILE}"
          ${pkgs.age}/bin/age-plugin-pq -identity -o "${AGE_IDENTITY_FILE}" "${AGE_KEYS_FILE}"
        '';
      };
      show-age = pkgs.writeShellApplication {
        name = "show-age";
        text = ''
          grep 'public key' "${AGE_KEYS_FILE}" | awk -F' ' '{print $NF}'
        '';
      };
    in {
      home.packages = with pkgs;
        [
          age
          devenv
          direnv
          gh
          gnumake
          jq
          ripgrep
          tig

          init-age
          show-age

          inputs.usql.packages.${pkgs.stdenv.hostPlatform.system}.default
          inputs.nixvim.packages.${pkgs.stdenv.hostPlatform.system}.${nixvim-output}
        ]
        ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux
        [
          (inputs.ai-browser.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
            opencode = opencode_base_package;
          })
        ];

      home.file = {
        pdbpp = {
          enable = true;
          target = ".pdbrc.py";
          text = ''
            import pdb
            class Config(pdb.DefaultConfig):
                sticky_by_default = True
          '';
        };
      };

      programs.zsh = {
        initContent = ''
          eval "$(direnv hook zsh)"
          eval "$(devenv hook zsh)"
        '';
      };
    };
  };
}
