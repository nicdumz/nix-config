{
  lib,
  config,
  inputs,
  system,
  ...
}:
let
  # flake.nix can't import these (nixConfig must be plain literals), so it
  # repeats them by hand; assert the two stay in sync. Compared against these
  # `let`-bound lists directly, not config.nix.settings.substituters, since
  # NixOS' own nix module appends further defaults (e.g. cache.nixos.org)
  # there that would break an equality check.
  substituters = [
    "https://nix-community.cachix.org"
    "https://numtide.cachix.org"
    "https://noctalia.cachix.org"
    # herdr's own prebuilt-binary release cache.
    "https://herdr.cachix.org"
    # lorenzorapetti/herdr-nix's plugin cache (unrelated project, similar name).
    "https://herdr-nix.cachix.org"
  ];

  trustedPublicKeys = [
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    "numtide.cachix.org-1:2ps1kLBUWjxIneOy1Ik6cQjb41X0iXVXeHigGmycPPE="
    "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    "herdr.cachix.org-1:3nH7IStRsS0ASfdonA0DCRR2ZrSCeWitZ7Kwew0cR4I="
    "herdr-nix.cachix.org-1:UpdsQYx39PK0PToKQaa2EFq19Lsjs1M9Ho+X7VNt9gs="
  ];

  flakeNixConfig = (import (inputs.self.outPath + "/flake.nix")).nixConfig;

  # Single source of truth for nix-ci.nix's `cachix` list, derived from the
  # lists above so there is exactly one place to edit when a cache is
  # added/removed/rotated.
  expectedNixCiCachix = lib.zipListsWith (substituter: publicKey: {
    name = lib.removeSuffix ".cachix.org" (lib.removePrefix "https://" substituter);
    public-key = publicKey;
    push = false;
  }) substituters trustedPublicKeys;

  nixCiConfig = import (inputs.self.outPath + "/nix-ci.nix");

  # NixCI's cache holds everything CI built for this repo, including flake
  # inputs that no public cache carries (e.g. oh-my-pi's omp). Kept out of the
  # lists above: it needs the netrc credentials from sops, so flake.nix's
  # nixConfig can't use it, and NixCI builds use it on their own regardless of
  # nix-ci.nix. Its nix-cache-info advertises priority 0; ask the public caches
  # (cache.nixos.org is 40, cachix 41) first.
  nixCiSubstituter = "https://cache.nix-ci.com?priority=45";
  nixCiPublicKey = "nix-ci:g3xV5BDTLtIBZr/A00IU1x0EtKKlb7YLgBN2SgYgM6A=";
in
{
  assertions = [
    {
      assertion = flakeNixConfig.extra-substituters == substituters;
      message = ''
        flake.nix's nixConfig.extra-substituters has drifted from
        nix/modules/nixos/cli/nix/default.nix. Update flake.nix to match.
      '';
    }
    {
      assertion = flakeNixConfig.extra-trusted-public-keys == trustedPublicKeys;
      message = ''
        flake.nix's nixConfig.extra-trusted-public-keys has drifted from
        nix/modules/nixos/cli/nix/default.nix. Update flake.nix to match.
      '';
    }
    {
      assertion = nixCiConfig.cachix == expectedNixCiCachix;
      message = ''
        nix-ci.nix's cachix list has drifted from
        nix/modules/nixos/cli/nix/default.nix. Update nix-ci.nix to match.
      '';
    }
  ];

  nixpkgs.hostPlatform = system;

  system = {
    stateVersion = "25.11";

    # Add git flake version to nixos label -- shown in boot entries.
    nixos.label =
      let
        s = inputs.self.sourceInfo;
        inherit (builtins) substring;
        version =
          if s ? lastModifiedDate && (s ? dirtyShortRev || s ? shortRev) then
            "flake.${substring 0 8 s.lastModifiedDate}.${s.dirtyShortRev or s.shortRev}"
          else
            "unknown";
      in
      lib.concatStringsSep ":" (
        (lib.sort (x: y: x < y) config.system.nixos.tags)
        ++ [
          # looks like "25.05.20250904.fe83bbd"
          config.system.nixos.version
          # either:
          #  - "flake.20250904.deadbeef"
          #  - "flake.20250904.deadbeef-dirty"
          #  - "unknown"
          version
        ]
      );

    # https://nixos.wiki/wiki/Automatic_system_upgrades
    autoUpgrade = {
      enable = true;
      flake = "github:nicdumz/nix-config";
      flags = [
        "-L" # print build logs
      ];
      dates = "02:00";
      randomizedDelaySec = "45min";
    };
  };

  ## Below is to align shell/system to flake's nixpkgs
  ## ref: https://nixos-and-flakes.thiscute.world/best-practices/nix-path-and-flake-registry

  # Make `nix repl '<nixpkgs>'` use the same nixpkgs as the one used by this flake.
  environment.etc."nix/inputs/nixpkgs".source = "${inputs.nixpkgs}";
  nix = {
    # this helps nixd find the right completions etc.
    nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];

    # make `nix run nixpkgs#nixpkgs` use the same nixpkgs as the one used by this flake.
    registry.nixpkgs.flake = inputs.nixpkgs;
    channel.enable = false; # remove nix-channel related tools & configs, we use flakes instead.

    # but NIX_PATH is still used by many useful tools, so we set it to the same value as the one
    # used by this flake.
    # https://github.com/NixOS/nix/issues/9574
    settings.nix-path = lib.mkForce "nixpkgs=/etc/nix/inputs/nixpkgs";

    # Perform garbage collection weekly to maintain low disk usage
    gc = {
      automatic = true;
      dates = "weekly";
      # also remove old generations
      options = "--delete-old";
    };

    ###

    settings = {

      # default is tiny, 64MiB something
      download-buffer-size = 512 * 1024 * 1024;
      # Enable flakes
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      # Substitutions. The public ones are kept as `let` bindings above and
      # checked against flake.nix's nixConfig by the assertions above.
      substituters = substituters ++ [ nixCiSubstituter ];
      trusted-public-keys = trustedPublicKeys ++ [ nixCiPublicKey ];
      # Credentials for cache.nix-ci.com (also covers nix-ci.com/api).
      netrc-file = config.sops.templates.ndumazet_netrc.path;

      # Fallback quickly if substituters are not available.
      connect-timeout = 25;

      trusted-users = [
        "root"
        "@wheel"
      ];

      # The default at 10 is rarely enough.
      log-lines = lib.mkDefault 25;

      # Optimize storage
      # You can also manually optimize the store via:
      #    nix-store --optimise
      # Refer to the following link for more details:
      # https://nixos.org/manual/nix/stable/command-ref/conf-file.html#conf-auto-optimise-store
      auto-optimise-store = true;

      # Very confused but apparently https://github.com/nix-community/home-manager/pull/3876 wants this.
      use-xdg-base-directories = true;
    };
  };
}
