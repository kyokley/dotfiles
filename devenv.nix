{
  pkgs,
  inputs,
  ...
}: let
  cacheName = "horus";
  sysc-greet = import ./modules/lib/sysc-greet.nix inputs.sysc-greet;
in {
  cachix = {
    pull = [cacheName];
  };

  # https://devenv.sh/basics/
  # env.GREET = "devenv";
  env = {
    GHOSTTY_RESOURCES_DIR = "";
  };

  # https://devenv.sh/packages/
  packages =
    [
      pkgs.bun
      inputs.bun2nix.packages.${pkgs.stdenv.hostPlatform.system}.default
    ]
    ++ (
      if pkgs.stdenv.hostPlatform.isLinux
      then [sysc-greet.packages.${pkgs.stdenv.hostPlatform.system}.default]
      else []
    );

  # https://devenv.sh/languages/
  # languages.rust.enable = true;

  # https://devenv.sh/processes/
  # processes.cargo-watch.exec = "cargo-watch";

  # https://devenv.sh/services/
  # services.postgres.enable = true;

  # https://devenv.sh/scripts/
  scripts = {
    hello.exec = ''
      echo
      echo "Welcome to"
      echo "Yokley's Dots" | ${pkgs.figlet}/bin/figlet -f slant | ${pkgs.lolcat}/bin/lolcat
      echo
    '';
    # nh.exec = ''
    #   secretspec run --provider keyring -- ${pkgs.nh}/bin/nh $@
    # '';
    push-cache.exec = ''
      nix flake archive --json | jq -r '.path,(.inputs|to_entries[].value.path)' | cachix push ${cacheName}
    '';
  };

  enterShell = ''
    hello
  '';

  # https://devenv.sh/tasks/
  # tasks = {
  #   "myproj:setup".exec = "mytool build";
  #   "devenv:enterShell".after = [ "myproj:setup" ];
  # };

  # https://devenv.sh/tests/
  # enterTest = ''
  #   echo "Running tests"
  #   git --version | grep --color=auto "${pkgs.git.version}"
  # '';

  # https://devenv.sh/pre-commit-hooks/
  # pre-commit.hooks.shellcheck.enable = true;
  git-hooks.hooks = {
    alejandra.enable = true;
    check-added-large-files.enable = true;
    check-case-conflicts.enable = true;
    check-executables-have-shebangs.enable = true;
    check-merge-conflicts.enable = true;
    # check-shebang-scripts-are-executable.enable = true;
    # check-yaml.enable = true;
    detect-private-keys.enable = true;
    # end-on-file-fixer.enable = true;
    flake-checker.enable = false;
    ripsecrets.enable = true;
    ruff.enable = true;
    ruff-format.enable = true;
    trim-trailing-whitespace.enable = true;
    yamlfmt.enable = true;
  };

  # See full reference at https://devenv.sh/reference/options/
}
