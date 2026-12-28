upstream: let
  nixpkgs = upstream.inputs.nixpkgs;
  legacyPackages =
    builtins.mapAttrs (system: _:
      import nixpkgs {
        inherit system;
        # Permit only this unfree package in the upstream package set.
        config = {
          allowUnfree = false;
          allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "sysc-greet";
        };
        # This devenv-nixpkgs pin pairs Sway 1.12 with libinput 1.32.
        overlays = nixpkgs.lib.optionals ((nixpkgs.rev or "") == "b85fb0e0ef73cf33bd9411b5cb0329e107265c8d") [
          (_final: prev: {
            sway-unwrapped = prev.sway-unwrapped.overrideAttrs (old: {
              patches =
                (old.patches or [])
                ++ [
                  (prev.fetchurl {
                    url = "https://github.com/swaywm/sway/commit/1652c54b73f67df17b7b4ab0b0f7048204aa8104.patch";
                    hash = "sha256-919tJn/PphnURJZ/8WGdZuU8KMhA87/Gns2G/yDZrHU=";
                  })
                ];
            });
          })
        ];
      })
    nixpkgs.legacyPackages;
  upstreamOutputs = (import "${upstream}/flake.nix").outputs (upstream.inputs
    // {
      nixpkgs = nixpkgs // {inherit legacyPackages;};
      # The upstream module refers to its own outputs while constructing outputs.
      self = upstream // outputs;
    });
  outputs =
    upstreamOutputs
    // {
      packages =
        builtins.mapAttrs (system: packages:
          packages
          // {
            default =
              if (upstream.rev or "") == "fc406221767da5557bace80e455db6312aac44bd"
              then packages.default.overrideAttrs (_: {vendorHash = "sha256-0746t7tudK0eM5wk9xblr+dhdDsxfluQ9VPLv1hFnMI=";})
              else packages.default;
          })
        upstreamOutputs.packages;
    };
in
  outputs
