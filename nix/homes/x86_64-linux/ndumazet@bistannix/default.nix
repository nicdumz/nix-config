# Overrides specific to bistannix
{ lib, ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        # Reuse multiplexed connections for an hour (avoids repeated handshakes).
        ControlMaster = "auto";
        ControlPersist = "60m";
        ControlPath = "~/.ssh/master-%r@%n:%p";
        # New PQ default identity (ssh-mldsa44-ed25519); github.com overrides to
        # the classical ecdsa384 key below since it doesn't support PQ keys yet.
        IdentityFile = "/home/ndumazet/.ssh/id_mldsa44-ed25519";

        # defaults from 25.05
        ForwardAgent = false;
        AddKeysToAgent = "no";
        Compression = false;
        ServerAliveInterval = 0;
        ServerAliveCountMax = 3;
        HashKnownHosts = false;
        UserKnownHostsFile = "~/.ssh/known_hosts";
      };
      "github.com" = lib.hm.dag.entryAfter [ "*" ] {
        IdentityFile = "/home/ndumazet/.ssh/id_ecdsa384";
      };
      qemu = lib.hm.dag.entryAfter [ "*" ] {
        HostName = "localhost";
        Port = 2222;
        # VM, reinstalled often.
        StrictHostKeyChecking = "no";
        UserKnownHostsFile = "/dev/null";
      };
    };
  };
}
