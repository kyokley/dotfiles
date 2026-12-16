{
  flake.modules.homeManager.jitoc = {
    inputs,
    pkgs,
    ...
  }: let
    codex = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex;
    jitoc = pkgs.writeShellApplication {
      name = "jitoc";
      text = ''
        dry_run=false
        describe=false
        show_help=false
        revset="@"
        while [[ $# -gt 0 ]]; do
          case "$1" in
            -h|--help)
              show_help=true
              shift
              ;;
            -n|--dry-run)
              dry_run=true
              shift
              ;;
            -d|--describe)
              describe=true
              shift
              ;;
            -r|--revisions)
              if [[ $# -lt 2 || -z "$2" || "$2" == -* ]]; then
                printf '%s requires a nonempty revset\n' "$1" >&2
                exit 2
              fi
              revset="$2"
              describe=true
              shift 2
              ;;
            *)
              printf 'Unknown option: %s\n' "$1" >&2
              exit 2
              ;;
          esac
        done

        if [[ "$show_help" == true ]]; then
          printf '%s\n' "Usage: jitoc [OPTIONS]"
          printf '%s\n' "Commit the jj working copy or describe selected revisions with an AI-generated message."
          printf '%s\n' ""
          printf '%s\n' "Options:"
          printf '%s\n' "  -d, --describe Update description instead of committing"
          printf '%s\n' "  -r, --revisions REVSET  Select revisions (implies --describe)"
          printf '%s\n' "  -n, --dry-run  Generate description but do not commit or describe"
          printf '%s\n' "  -h, --help     Show this help message"
          printf '%s\n' ""
          printf '%s\n' "jj may create snapshots while inspecting working copy."
          exit 0
        fi

        diff="$(
          ${pkgs.jujutsu}/bin/jj --no-pager --color never diff --git -r "$revset"
        )"

        if [[ -z "$diff" ]]; then
          printf '%s\n' "Nothing to describe"
          exit 1
        fi

        prompt="Generate only the commit message. Do not run tools or modify the repository.
        $(< ${./commands/conventional-commit-ai-prompt.md})"

        if ! message="$(
          printf '%s\n' "$diff" | ${codex}/bin/codex exec --skip-git-repo-check --sandbox read-only --color never "$prompt"
        )"; then
          printf '%s\n' "Failed to generate description" >&2
          exit 1
        fi

        if [[ -z "''${message//[[:space:]]/}" ]]; then
          printf '%s\n' "Generated description is blank" >&2
          exit 1
        fi

        subject_pattern='^[a-z][a-z0-9]*(\([^()]+\))*!?: .+'
        if [[ ! "$message" =~ $subject_pattern ]]; then
          printf '%s\n' "Generated description must start with a Conventional Commit subject" >&2
          exit 1
        fi

        if [[ "$dry_run" == true ]]; then
          printf '%s\n' "$message"
          exit 0
        fi

        if [[ "$describe" == true ]]; then
          ${pkgs.jujutsu}/bin/jj describe -r "$revset" -m "$message"
        else
          ${pkgs.jujutsu}/bin/jj commit -m "$message"
        fi
        echo
        printf '%s\n' "$message"
      '';
    };
  in {
    home = {
      packages = [jitoc];
      shellAliases = {
        jjitoc = "jitoc";
      };
    };
  };
}
