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
  services.userborn = {
    enable = true;
    # 26.11's one-shot import of update-users-groups.pl state runs whenever
    # /var/lib/nixos/uid-map exists and /var/lib/userborn doesn't. Both hold on
    # every boot with a tmpfs root and a persisted (stale) /var/lib/nixos, so it
    # re-seeded pre-pinning uids/gids over our pinned ones.
    importLegacyState = false;
  };

  users = {
    mutableUsers = false;

    users =
      let
        ndumazetKeys = [
          # TODO: formalize this.
          "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAOcb7ccUqbMWienuc9XXIDF/cB3uJVtxX7pc9FrNabW2qGgqioG+B3G9kcT/i+TK/2RB+iAmgKjTVMEewn5EAhotjiNaZ4NvDIFHPcNwT6+8weI2GZjUPBP7sSmeMXuZHXj0py6YfK6nIQn8bu44HjA4owwRdwWBEAVIkNso8MxYX42j+v+qAgzg4Elp4Zf1W4uKawrDlkhCnUFEfrgZRKWLUt9Q88KD09dylNu6COW6GwCNAo7Z0Jc7x6nSqhXc07w57L2/nny8BpLRwVu3IZp/oJodil+R4g6rjM2z4ZHkQ4MqyaBj9SDrhs1Lu05c8dbBpPTXK4vzd7QgEQYCxlQ+EDsvOHHXiLU5FSTyGZUvExGVyyoR+TBxY7t7ANCHDB1cslef/Cx2juTsQcRM0WT10okznTBuJ9yb0Sl43BEUq3SfBCEWk3iAoUMuhdi1uaKdhuDR2AzJUs/NiFQdY8rlLNQiRMiRqGJcR+5YPWfo5h244pQJHx7CJX19MgEklYKRqVqm1ZvXw+ghCoIzln1fnc3nssQWFdG1qXE+4einDKDZzzhKpMs5e1egQ9Ce8Uo3aPM02JokF3j9TrYIu34sbNDEGW4fjJakzhvEd8azjrcRIEmUfM6/i0ALZRhxu+btEx4VXVI6WPqK09Pt1+PPRl8LMtvC6NhdThmQhCPbAQ4DW6y8AhfBniZxm+e+i98U4MIHAorC6kxxALdLMOe6muElH8VI2gS1yjssHaN4LM73C8oM2SDGlPnE4d/3A0Fj7GBekyQjKIJSXfAgo3SeSyYwKlzro2KkLXNtPZHHrqHVnDxkIwuAVFw8Uo7KZ8NQDw0XIbNV3AB2pKn1xYSDQqCihlD3TZtfYJjc2L+BcwDOB9XpCHca+Se8OPjsCZ+1cXTw92mez7UNYcFxCTXwGiJh8r5WRHB9n/lgKfcuCWlZengwHlwxlKlfT1/EDTK5xIcedPza3609pbMfaJUOpybSE88lw1ZJCFCnHlZxIGn949fD0YrNivYpiiNWvjLre4Cz7wI3XYO3faFYYZziYHwYgu7Hp3Haa3ia8uYWo2zCzA1MWmEMTo7ky6R5yYOBGKYriok9pJYnGKDSXlyW5SEtM0M0Fp2zTJ+oN3X5rHdjN3oeo1I0Pq2hrSvFS1gM9RMse+dZ3FjmkgiOFkM+A1CiuG8BXZKQhCbD+evk1HUCiZ61pEoPUlOrb9BIZQV3kwbzuEmBLMHOI+M8QMloK22nVtAzDBsZg50bfIdtlKd5dsGwxgTDj+NIFwrRqqmS676kS2NUJSvjbrRfbl0kLxAfMEOt4WgQfHSxln/sBf85UqopmwifnWWUMhbvuNDzB5zFPRAvUAddk3jLJ0HbH9XR50Q1mAsB5fgf+4sr6iAnaOMtKlGRTG2jPHivZD3zCvB6oQYUTAzdR2LYYV0lppAW22rd/g6wha7hi7+uVcTNu+odItj+U7QkyHh1mf3TgJ2EGuIe83JmftfV3c2nAjPYaRi70A1ITXS+axRDz5qtLXg09V/kdq2D9Xmpv9jyU5RQoIrX0vI4BteSF1ICSCGlCFlbnX1ZspFvHOV+8Z42X+hh1pdevKR33aFfmDnlMQg3+Y3XyevkbWyrYPa7wfHB6odaEVEf7sVu5/vMyS8DpD7w7cVSLBgwJmtBH/ADLM05uuUfVPWD45oa17agZcmdg7atZYcImM5nl+fcjM17kkEE/1gfWP9wa3H6RFaOp5xovjiFfHG35eG1p3VvqdxDGne3K8hv2eaUalk8ZjJjeke8OEqVms/nNdlkd ndumazet@bistannix mldsa"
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
