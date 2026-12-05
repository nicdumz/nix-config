{ config, pkgs, ... }:
{
  services.openssh = {
    enable = true;
    # Default opens for all interfaces and it's not smart for the router.
    # TODO: sort of brittle condition, think about multiple interfaces etc.
    openFirewall = config.nicdumz.firewall.interface == "";
  };
  programs.gnupg.agent.pinentryPackage = pkgs.pinentry-curses;
  nicdumz.firewall.tcp = [ 22 ];
  systemd.services.sshd.unitConfig.RequiresMountsFor = [ "/etc/ssh" ];
}
