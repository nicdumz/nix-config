{
  lib,
  pkgs,
  config,
  ...
}:
{
  snowfallorg.users = {
    ndumazet = {
      create = lib.mkDefault true;
      admin = true;
    };
  };

  sops.secrets = {
    ndumazet_hashed_password.neededForUsers = true;
  };

  # Support systemd users.
  services.userborn.enable = true;

  users = {
    mutableUsers = false;

    users =
      let
        ndumazetKeys = [
          # TODO: formalize this.
          "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIIU3bA3q9/SlrUXzsApLaVkUDAlQY1c5PMmnoC+XnmjOAAAABHNzaDo= ndumazet@bistannix nano"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFeZrJIplZgcHGOK5UE7nuh26MgKnOuLhizn/M8UoU7v work macbookpro"
          "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAOPREddNMbV9EZJiCXVlcL/1Q1jAcOhm/ihfmNHddBonrLBqGjpzrdNrjhqv9nI61IARbmKDuzJGElQbc3Sdm8qrbaRNpuMeNn57gC5eoxSTteCjm8LhdegXrpmHxNZ/LpFpCCDSkMpW4RCWzjayvDBXn8VSW+P+zb92II2yoiA2tZsT6+RhVaK2XzF8Rdj7v/iWqa59RInHOzXa6exTRsJGiQAMUZ4ytv5cBVTPzqd+W0FpPzberyFD5S6gKl/ksiGfod6CvcLNfLT2KQcgBk7Jv9MzvGzGfGgf56MKDlT2itBmwkKZziM6/Va+0KyRbgO4ZmVgN1Qw7SJVTkXKdC2LXdR1i0s6Lc1ZphCBDCnt4umEkyWcTNvYIKAGfbIpyKYMJS8ktEgMn8G9N91I/iV5qPqV2fPoYvZIFu0yetPHn/JLMuJ54ZkrfKEduYAUqJ+XWz5QRYpnN+enRWDg401Ct44bb2UzPgY2s/UeldkGdbcD+NyqgAtf+i1uH4EY6HkEiqIzrV7QcMQ4QKuI3OKRKvIyG/VIZ6uv/2uv+SkMi061GA9pS9s8U9hQR3Fc4E7iwFoKRL+8RtgXG8m+lurKvIBKskgWZEKXl50N1qxR4MS4n0qpJ+MaCu05f5YjWd9YldhK5FqPlPdzq1mQW6foxX04dvsjazk+D6CPaFpETHZ4iSOPhTblT2h3HNzL/CVBO4u/N8MD49rse4/LFIfICKFsRcRrkZjgUZJCjedwjQ6bYlmKWkzwIo897TraZ7dtFZWr+UG+o88UVxr6q7Mg4Eanp8/6EAFMXTMZVjtEuTCRdSkxPYL2TilccMRFs92LeUBmHmqGhQJOEkiJm/BpZEYTpREaF73XdGx9N3FRv9WpVO7e+jfUY7eX8N1fr9dW0uCnwp/qb2cnqeXr7ysr+WFoYAEnY5aTXQOR96EsEEIWHeio/tUevBpIFjcRH80OkvHDgK8UuFBy8j+DLuf5chMJkgQdOK0uJMm+qh7RsTarO1x9BlkS9EGYsvR4ukdh9LAa6ZOYMYubTAZebJJ61/cfyotFkxQJgwsTnowZPnXMkZJpgHKNRPkj9va3EWsXQBSQEOvnMLH8kChfj4vsVQjOwpVU589idTNMDvyMekmY4TaBCt+uuMRBcw9kN6q99dH7mFl8wz3VsHk2yNTdypDb7NAyHnhdN7hTVau5UsC/YeBG/YRZ+8rC55gWEAp7Jsy3LoLWfdMduxfh0vEHIfeIV+Qb7SZa/mQST8xCGK/wzlfOAW2bMUXX94CJS1sH+KRQVb34My9D/Zo3jEToKZV7YEyeDMGbYqGJYQlXGr/gaiybVWJPmtVM5q2KjIoaCldcYIp4gIHb+Vy5Xq0/T8mqzFxOVBq3Qc2F8D+78iaxCN0PeZjskF2Xrj3ZL0LR+McLowK6hsUdT/drzfK1RbxkhMw0KdiWLooFm6eH/USQId+oaq1tf0nbX4b7XdQIeTtltizVzQtUarai7nrbVuuiTI/j9WMBg510nm9ao6IDEaeP2WTI2QUJfUJWxa5/qnGPqDyb8PSvDmnLOeCn8ORmMtTN8qD1jbEtrsRMfytVyCbcUQGqDQCP+GYhKKwMeGAq/Td0HQtJXM8KUpeqM1FIep2Ry9Ztag+heehmbETwrjfSSYFNcayQ7iqB4iIvoP69z2kXe5BG3AqKrkxsXCY+Xa4mc2S7h8GevdJo7S2bVSMSh2w9dB8gmXCVsOP+XdFT9/Uvg6enWKfRC5PkbHffuaQkR/PERcF5fc2F7OyTN+1/Dcu9z46bAf7gD work macbookpro"
        ];
      in
      {
        ndumazet = {
          isNormalUser = true;
          extraGroups = [ "wheel" ]; # Enable ‘sudo’ for the user.
          createHome = true;
          uid = 1000; # Debian defaults.
          openssh.authorizedKeys.keys = ndumazetKeys;
          hashedPasswordFile = config.sops.secrets.ndumazet_hashed_password.path;
        };

        root = {
          # NOTE: no passwd, no need for direct login.
          uid = 0;
          openssh.authorizedKeys.keys = ndumazetKeys;
        };
      };

    defaultUserShell = pkgs.fish;
  };
  # This is technically needed to not have assertions failing due to
  # defaultUserShell. But actual configuration happens in home-manager below.
  programs.fish.enable = true;

  assertions =
    let
      # If the user is created I always want a home-configuration for it.
      createAssert = n: v: {
        assertion = !v.create || (builtins.hasAttr n config.home-manager.users);
        message = "${config.networking.hostName}: user '${n}' will be created but has no home configuration";
      };
      # userborn hands out dynamic ids from 999 downwards without reserving pinned ones: a pin
      # in 901-999 eventually collides with a dynamic user and that user/group is never created.
      pinAssert = kind: n: id: {
        assertion = id == null || id <= 900 || id >= 1000;
        message = "${config.networking.hostName}: ${kind} '${n}' pins id ${toString id} in the dynamic band 901-999, pin it in 801-900";
      };
    in
    lib.attrsets.mapAttrsToList createAssert config.snowfallorg.users
    ++ lib.attrsets.mapAttrsToList (n: u: pinAssert "user" n u.uid) config.users.users
    ++ lib.attrsets.mapAttrsToList (n: g: pinAssert "group" n g.gid) config.users.groups;
}
