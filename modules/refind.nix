{ inputs, ... }:
{
  nixos.base = {
    # Keep the previous module under a separate option name so Nixpkgs can
    # still report other removed options normally.
    imports = [
      (
        {
          config,
          options,
          lib,
          pkgs,
          ...
        }@args:
        let
          legacy = import "${inputs.nixpkgs-refind}/nixos/modules/system/boot/loader/refind/refind.nix" (
            args
            // {
              config = config // {
                boot = config.boot // {
                  loader = config.boot.loader // {
                    refind = config.boot.loader.refindLegacy;
                  };
                };
              };
            }
          );
        in
        {
          options.boot.loader.refindLegacy = legacy.options.boot.loader.refind;
          inherit (legacy) config meta;
        }
      )
    ];

    nixpkgs.overlays = [
      (_final: prev: {
        refind =
          (import inputs.nixpkgs-refind {
            system = prev.stdenv.hostPlatform.system;
          }).refind;
      })
    ];
  };
}
