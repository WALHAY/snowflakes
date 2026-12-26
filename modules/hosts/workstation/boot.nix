{ inputs, ... }:
{
  nixos.workstation =
    {
      lib,
      pkgs,
      ...
    }:
    let
      refindShare = "${pkgs.refind}/share/refind";
      refindAssetFiles =
        lib.concatMap (directory: lib.filesystem.listFilesRecursive "${refindShare}/${directory}")
          [
            "fonts"
            "icons"
            "images"
          ];
      refindAssets = lib.listToAttrs (
        map (file: {
          name = builtins.unsafeDiscardStringContext (lib.removePrefix "${refindShare}/" (toString file));
          value = file;
        }) refindAssetFiles
      );
      material3 = inputs.material3-boot;
      material3AssetFiles = lib.filter (
        file: lib.hasSuffix ".png" (toString file) || lib.hasSuffix "/theme.conf" (toString file)
      ) (lib.filesystem.listFilesRecursive material3);
      material3Assets = lib.listToAttrs (
        map (file: {
          name = builtins.unsafeDiscardStringContext (
            "themes/material3/${lib.removePrefix "${material3}/" (toString file)}"
          );
          value = file;
        }) material3AssetFiles
      );
    in
    {
      boot.kernelPackages = pkgs.linuxPackages_latest;

      boot.loader = {
        systemd-boot.enable = false;
        grub.enable = false;
        refindLegacy = {
          enable = true;
          maxGenerations = 10;

          # The NixOS rEFInd module currently copies only the EFI executable.
          # Without rEFInd's fonts, icons, and images its graphical menu is
          # effectively blank on this machine.
          additionalFiles =
            refindAssets
            // material3Assets
            // {
              # Material3-Boot has no NixOS icon; use its Linux icon.
              "themes/material3/icons/os_nixos.png" = "${material3}/icons/os_linux.png";
            };

          # Show only the entries maintained here. The module hard-codes the
          # second menu item as the default, so keeping Windows first makes the
          # newest generated NixOS generation the default selection.
          extraConfig = ''
            include themes/material3/theme.conf
            scanfor manual

            menuentry "Windows" {
              icon /EFI/refind/themes/material3/icons/os_win.png
              volume e0c93891-eecf-4fb1-b153-016b5c4764d1
              loader /EFI/Microsoft/Boot/bootmgfw.efi
              ostype Windows
            }
          '';
        };
        efi = {
          canTouchEfiVariables = true;
          efiSysMountPoint = "/boot";
        };
        timeout = 25;
      };
    };
}
