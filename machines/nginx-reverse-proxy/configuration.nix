{
  modulesPath,
  lib,
  ...
}: {
  imports = [
    "${modulesPath}/profiles/qemu-guest.nix"

    ../../global.nix

    ../generic/intel-cpu.nix

    ./nginx.nix
    ./mediamtx.nix
  ];

  nixpkgs = {
    hostPlatform = lib.mkDefault "x86_64-linux";
  };

  boot = {
    initrd = {
      availableKernelModules = [
        "ata_piix"
        "uhci_hcd"
        "virtio_pci"
        "virtio_scsi"
        "sd_mod"
      ];
    };

    loader = {
      grub = {
        enable = true;
        device = "/dev/sda";
      };
    };
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-uuid/c374978e-70e7-4d49-a1ee-df2101480ce9";
      fsType = "ext4";
    };
  };
  swapDevices = [];

  time = {
    timeZone = "America/Indiana/Indianapolis";
  };

  networking = {
    firewall = {
      enable = true;
      allowedTCPPorts = [80 222 443 389 636 1414 1415 50300 55000];
      allowedUDPPorts = [80 222 443 389 636 1414 1415 50300 55000];
    };
  };

  services = {
    tailscale = {
      enable = true;
      useRoutingFeatures = "both";
    };

    openssh = {
      enable = true;
      ports = [222];
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "prohibit-password";
        AllowUsers = ["fizzyapple12"];
      };
    };
  };
}
