{ config, pkgs, ... }:
{
  services.openssh = {
    enable = true;
    # Overriding hostKeys replaces the defaults, so rsa and ed25519 are repeated.
    # The ed25519 key doubles as the sops-nix age identity until the PQ age keys land.
    hostKeys = [
      {
        type = "rsa";
        bits = 4096;
        path = "/etc/ssh/ssh_host_rsa_key";
      }
      {
        type = "ed25519";
        path = "/etc/ssh/ssh_host_ed25519_key";
      }
      {
        type = "mldsa44-ed25519";
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
      }
    ];
    # Default opens for all interfaces and it's not smart for the router.
    # TODO: sort of brittle condition, think about multiple interfaces etc.
    openFirewall = config.nicdumz.firewall.interface == "";
  };
  programs.gnupg.agent.pinentryPackage = pkgs.pinentry-curses;
  nicdumz.firewall.tcp = [ 22 ];
  systemd.services.sshd.unitConfig.RequiresMountsFor = [ "/etc/ssh" ];
}
