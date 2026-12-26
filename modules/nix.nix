{
  nixos.base = {
    nix = {
      settings.experimental-features = [
        "nix-command"
        "flakes"
      ];

      # Bound store growth while retaining recent generations for rollback.
      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 30d";
        randomizedDelaySec = "1h";
      };

      # Deduplicate the store in a scheduled job, rather than on every build.
      optimise = {
        automatic = true;
        dates = [ "weekly" ];
      };
    };
    nixpkgs.config.allowUnfree = true;
  };

  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];

  perSystem = { pkgs, ... }: { formatter = pkgs.nixfmt; };
}
