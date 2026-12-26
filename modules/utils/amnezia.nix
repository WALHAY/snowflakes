{
  nixos.base = { pkgs, ... }: {
    programs.amnezia-vpn = {
      enable = true;
      # Keep the GUI and daemon on the same patched package via the NixOS module.
      # Strip only the trailing literal \n, preserving the PEM's internal ones.
      # https://github.com/NixOS/nixpkgs/issues/474746#issuecomment-5535458010
      package = pkgs.amnezia-vpn.overrideAttrs (oldAttrs: {
        preConfigure = (oldAttrs.preConfigure or "") + ''
          export PROD_AGW_PUBLIC_KEY="$(printf '%s' "$PROD_AGW_PUBLIC_KEY" | sed 's/[\\]n$//')"
          export DEV_AGW_PUBLIC_KEY="$(printf '%s' "$DEV_AGW_PUBLIC_KEY" | sed 's/[\\]n$//')"
        '';
      });
    };
  };
}
