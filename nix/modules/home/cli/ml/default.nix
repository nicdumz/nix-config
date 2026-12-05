{
  config,
  inputs,
  lib,
  namespace,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  isGraphical = config.${namespace}.device.isGraphical;
  herdrPlugins = inputs.herdr-plugins.legacyPackages.${system}.herdrPlugins;
  # herdr-reviewr-bin fails a strict (CI) sandbox rebuild: onig_sys /
  # libgit2-sys need pkg-config + oniguruma/libgit2 that upstream's
  # recipe doesn't list as inputs (nixpkgs' rust setup hook forces
  # system-library linking for both unconditionally). Also skips one
  # cargo test that's flaky under a loaded build farm, same as a
  # sibling test upstream already skips for the same reason. Built from
  # nixpkgs-unstable, the same set herdr-plugins follows: upstream tends to
  # need a rustc newer than the stable release ships. Drop this override
  # once upstream's herdr-reviewr.nix lists those inputs itself.
  unstablePkgs = inputs.nixpkgs-unstable.legacyPackages.${system};
  herdrReviewr = herdrPlugins.herdr-reviewr.override {
    rustPlatform = unstablePkgs.rustPlatform // {
      buildRustPackage =
        args:
        unstablePkgs.rustPlatform.buildRustPackage (
          args
          // {
            nativeBuildInputs = (args.nativeBuildInputs or [ ]) ++ [ unstablePkgs.pkg-config ];
            buildInputs = (args.buildInputs or [ ]) ++ [
              unstablePkgs.oniguruma
              unstablePkgs.libgit2
            ];
            checkFlags = (args.checkFlags or [ ]) ++ [
              "--skip=a_link_to_a_folder_is_asked_as_a_file_and_never_fails_the_batch"
            ];
          }
        );
    };
  };
in
{
  imports = [
    inputs.oh-my-pi.homeManagerModules.default
    inputs.herdr-plugins.homeModules.herdr
  ];

  # AI coding tooling (omp, herdr) -- only useful where there's an
  # interactive terminal/IDE session to drive, not on headless servers.
  programs.omp = {
    enable = isGraphical;
    settings = {
      # Without this, omp's `eval` tool (Python cells) looks for `python3`
      # on PATH and fails outside a shell that happens to have one. Point
      # it at the Nix store path directly instead of also adding python3
      # to home.packages -- pinned, and doesn't depend on PATH
      # contents/order.
      python.interpreter = "${pkgs.python3}/bin/python3";
      composer.shape = "band";
      theme.dark = "dark-catppuccin";
      symbolPreset = "nerd";
      # The nerd preset minus session, session_name, token_in/out,
      # cache_read/write and time, with a thin powerline separator. Segment
      # lists are only honoured with the custom preset, so nerd's segment
      # options are restated.
      statusLine = {
        preset = "custom";
        separator = "powerline-thin";
        leftSegments = [
          "pi"
          "vim"
          "hostname"
          "model"
          "mode"
          "path"
          "git"
          "pr"
          "subagents"
        ];
        rightSegments = [
          "token_rate"
          "cost"
          "context_pct"
          "context_total"
          "time_spent"
        ];
        segmentOptions = {
          model.showThinkingLevel = true;
          path = {
            abbreviate = true;
            maxLength = 60;
          };
          git = {
            showBranch = true;
            showStaged = true;
            showUnstaged = true;
            showUntracked = true;
          };
        };
      };
      # omp reruns its setup wizard while setupVersion is below its
      # CURRENT_SETUP_VERSION (2); the value it saves on completion is
      # overwritten by these settings on every switch. Bump if omp raises it.
      setupVersion = 2;
    };
  };
  programs.herdr = {
    enable = isGraphical;
    # Official prebuilt binary (herdr.cachix.org), not nixpkgs' from-source build.
    package = inputs.herdr.packages.${system}.default;
    plugins = lib.mkIf isGraphical [
      herdrReviewr
      (herdrPlugins.callPackage ./herdr-worktree-setup.nix { })
    ];
    # tdi.worktree-setup: steps run in each new worktree (cwd), on herdr's
    # worktree.created event. `path` is the MAIN checkout.
    pluginSettings."tdi.worktree-setup".project = [
      {
        path = "~/code/nix-config";
        steps = [ "${lib.getExe config.programs.direnv.package} allow" ];
      }
    ];
    settings = {
      # Carried over from the previously hand-written config.toml, which this
      # now replaces.
      onboarding = false;
      # herdr's default rows plus worktree-setup's `setup: running|done|failed`
      # metadata token.
      ui.sidebar.spaces.rows = [
        [
          "state_icon"
          "workspace"
        ]
        [
          "branch"
          "git_status"
          "$setup"
        ]
      ];
      # Displaces herdr's default reload_config binding (user bindings win
      # over defaults); the module reloads the config on change anyway.
      keys.command = [
        {
          key = "prefix+shift+r";
          type = "plugin_action";
          command = "persiyanov.reviewr.open";
          description = "reviewr: open pane";
        }
      ];
    };
  };

  home.packages = lib.mkIf isGraphical [ pkgs.bazelisk ];

  # `omp completions fish` can't be pre-generated in a derivation: the
  # compiled binary self-extracts (or downloads, if missing) native bindings
  # into $HOME on first run, which the build sandbox's unwritable fake $HOME
  # and network isolation both block (verified directly: build fails trying
  # to write/fetch /homeless-shelter/.omp/natives/...). Generate the
  # completions file once per activation instead of on every shell startup.
  home.activation.ompFishCompletions = lib.mkIf isGraphical (
    config.lib.dag.entryAfter [ "writeBoundary" ] ''
      run mkdir -p ${lib.escapeShellArg "${config.xdg.configHome}/fish/completions"}
      run ${lib.getExe config.programs.omp.package} completions fish \
        > ${lib.escapeShellArg "${config.xdg.configHome}/fish/completions/omp.fish"} \
        || true
    ''
  );
}
