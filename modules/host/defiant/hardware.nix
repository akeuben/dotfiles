{
    den.aspects.hardware.defiant = {
        nixos = { config, lib, modulesPath, ... }: {
            imports = [ 
                (modulesPath + "/installer/scan/not-detected.nix")
            ];

            boot.initrd.availableKernelModules = [ "ahci" "xhci_pci" "usb_storage" "sd_mod" "rtsx_pci_sdmmc" ];
            boot.initrd.kernelModules = [ ];
            boot.kernelModules = [ "kvm-intel" ];
            boot.extraModulePackages = [ ];

            fileSystems."/" =
            { device = "/dev/disk/by-label/root";
                fsType = "btrfs";
            };

            fileSystems."/boot" =
            { device = "/dev/disk/by-label/boot";
                fsType = "vfat";
                options = [ "fmask=0022" "dmask=0022" ];
            };

            swapDevices = [ ];

            networking.useDHCP = lib.mkDefault true;

            nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
            hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
        };
    };
}
