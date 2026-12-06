{ config, pkgs, ... }:
{
  services.openssh = {
    enable = true;
    # PQ only: the default also generates and serves rsa and ed25519 host keys.
    hostKeys = [
      {
        type = "mldsa44-ed25519";
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
      }
    ];
    settings = {
      HostKeyAlgorithms = "ssh-mldsa44-ed25519";
      PubkeyAcceptedAlgorithms = "ssh-mldsa44-ed25519";
      # Hybrid PQ key exchange only; any client that can verify an mldsa44
      # host key already supports these.
      KexAlgorithms = [
        "mlkem768x25519-sha256"
        "sntrup761x25519-sha512"
        "sntrup761x25519-sha512@openssh.com"
      ];
    };
    # Default opens for all interfaces and it's not smart for the router.
    # TODO: sort of brittle condition, think about multiple interfaces etc.
    openFirewall = config.nicdumz.firewall.interface == "";
  };
  programs.gnupg.agent.pinentryPackage = pkgs.pinentry-curses;
  nicdumz.firewall.tcp = [ 22 ];
  systemd.services.sshd.unitConfig.RequiresMountsFor = [ "/etc/ssh" ];
}
