{
  namespace,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.disko.nixosModules.disko
    ./windows-dual.nix
  ];

  boot.kernelModules = [ "kvm-intel" ]; # Will run VMs.

  disko.devices = lib.${namespace}.mkEncryptedDiskLayout {
    swapsize = 32;
    device = "/dev/disk/by-id/WD_BLACK_SN770_2TB_230502467307";
  };

  # Staged by secrets/push_pq_keys.fish; native PQ identity, additive to the
  # classical ssh-to-age fallback (sops-nix tries both, not either/or).
  sops.age.keyFile = "/var/lib/sops-nix/key.txt";

  ${namespace} = {
    device.type = "desktop";
    persistence.enable = true;
    scaling = {
      defaultFontSize = 16;
      factor = 1.25;
    };
    # Disable for now
    # ollama.enable = true, I haz Claude etc
    boot.resolution = "3840x2160";
    # TODO: move to laptop?
    work.enable = true;
  };
  services.xserver.videoDrivers = [ "amdgpu" ];

  networking.networkmanager.enable = false;
  networking.useDHCP = false;
  # `networkctl` is nice, afterall.
  systemd.network = {
    enable = true;

    links."10-lan" = {
      matchConfig = {
        Type = "ether";
        MACAddress = "f0:2f:74:79:de:79";
      };
      linkConfig = {
        Name = "lan0";
        RxBufferSize = 8184;
        TxBufferSize = 8184;
      };
    };
    networks."10-lan" = {
      matchConfig.Name = "lan0";
      linkConfig.RequiredFamilyForOnline = "both";
      networkConfig = {
        DHCP = "ipv4";
        IPv6AcceptRA = true;
      };
      dhcpV4Config = {
        UseHostname = false;
        UseNTP = false;
        UseSIP = false;
        ClientIdentifier = "mac";
      };
    };

    links."20-downed" = {
      matchConfig = {
        Type = "ether";
        MACAddress = "04:7c:16:cd:c5:cf";
      };
      linkConfig.Name = "downed-lan0";
    };
    networks."20-downed" = {
      matchConfig.Name = "downed-lan0";
      linkConfig.ActivationPolicy = "always-down";
    };

    wait-online = {
      timeout = 20; # seconds
      extraArgs = [
        "--interface=lan0"
      ];
    };
  };
}
