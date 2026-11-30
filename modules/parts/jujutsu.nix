{
  flake.modules.homeManager.common = {
    lib,
    fullName,
    pkgs,
    username,
    hostName,
    ...
  }: {
    home.packages = with pkgs; [
      lazyjj
      jjui
      difftastic
      alejandra
      ruff
      delta
    ];
    programs = {
      jujutsu = {
        enable = true;
        settings = {
          user = {
            email = lib.mkDefault "${username}@${hostName}";
            name = lib.mkDefault fullName;
          };
          ui = {
            default-command = "st";
            diff-editor = ":builtin";
            pager = "less -FRSX";
            # diff-formatter = ":git";
            diff-formatter = "delta";
          };
          merge-tools = {
            delta = {
              diff-command = ["${pkgs.delta}/bin/delta" "$left" "$right"];
              diff-expected-exit-codes = [0 1];
            };
            diffconflicts = {
              program = "nvim";
              merge-args = [
                "-c"
                "nnoremap <silent> H :<C-U>tabp<CR>"
                "-c"
                "nnoremap <silent> L :<C-U>tabn<CR>"
                "-c"
                "let g:jj_diffconflicts_marker_length=$marker_length"
                "-c"
                "JJDiffConflicts!"
                "$output"
                "$base"
                "$left"
                "$right"
              ];
              merge-tool-edits-conflict-markers = true;
            };
          };
          fix.tools = {
            "1-ruff-lint" = {
              command = "${pkgs.ruff}/bin/ruff check --fix --quiet --stdin-filename=$path -";
              patterns = ["glob:'**/*.py'"];
            };
            "2-ruff-lint" = {
              command = "${pkgs.ruff}/bin/ruff format --stdin-filename=$path -";
              patterns = ["glob:'**/*.py'"];
            };
            alejandra = {
              command = "${pkgs.alejandra}/bin/alejandra -";
              patterns = ["glob:'**/*.nix'"];
            };
            prettier = {
              command = "${pkgs.prettier}/bin/prettier --stdin-filepath=$path";
              patterns = ["glob:'**/*.js'"];
            };
          };
          revset-aliases = {
            "closest_pushable(to)" = ''heads(::to & mutable() & ~description(exact:"") & (~empty() | merges()))'';
            "recent()" = ''committer_date(after:"1 month ago")'';
          };
          revsets = {
            bookmark-advance-to = "closest_pushable(@)";
            log = "@ | ancestors(trunk()..(visible_heads() & (tracked_remote_bookmarks() | bookmarks() | mine()) & recent()), 3) | trunk()";
          };
          aliases = {
            ba = [
              "bookmark"
              "advance"
            ];
          };
        };
      };
      jjui = {
        enable = true;
        settings = {
          bindings = [
            {
              key = "ctrl+j";
              action = "ui.preview_scroll_down";
              scope = "ui.preview";
            }
            {
              key = "ctrl+k";
              action = "ui.preview_scroll_up";
              scope = "ui.preview";
            }
            {
              key = "ctrl+down";
              action = "ui.preview_scroll_down";
              scope = "ui.preview";
            }
            {
              key = "ctrl+up";
              action = "ui.preview_scroll_up";
              scope = "ui.preview";
            }
          ];
        };
      };
    };
  };
}
