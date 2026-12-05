{
  inputs,
  namespace,
  lib,
  ...
}:
{
  imports = [
    inputs.disko.nixosModules.disko
  ];

  disko.devices = lib.${namespace}.mkDiskLayout {
    swapsize = 16;
    # Take no chances and refer to the precise part.
    device = "/dev/disk/by-id/SAMSUNG_MZAL41T0HBLB-00BLL_S75WNE0W807108";
  };

  # Staged by secrets/push_pq_keys.fish; native PQ identity, additive to the
  # classical ssh-to-age fallback (sops-nix tries both, not either/or).
  sops.age.keyFile = "/var/lib/sops-nix/key.txt";

  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;

  ${namespace} = {
    device.type = "laptop";
    persistence.enable = true;
    scaling = {
      defaultFontSize = 14;
      factor = 0.8;
    };
    work.enable = true;
  };
}
