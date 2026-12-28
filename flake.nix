{
  description = "Home Manager profiles, portable wrapped programs, and the home-server NixOS host";

  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/*";
    nixpkgs-unstable.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1";
    # Only for the coding agents, which need frequent updates. Separate, so that
    # an update does not change home-server.
    nixpkgs-agents.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Programs wrapped together with their configuration. See wrappers/.
    nix-wrapper-modules = {
      url = "github:nix-community/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # The plugins of the coding agents. Claude Code downloads its own copy
    # (dotfiles/claude/settings.json), wrappers/opencode.nix reads these.
    caveman = {
      url = "github:JuliusBrussee/caveman";
      flake = false;
    };
    simple-english = {
      url = "github:AminBlg/SimpleEnglish";
      flake = false;
    };

    # --- home-server and the installer ISO only ---------------------------
    agenix = {
      url = "https://flakehub.com/f/ryantm/agenix/*";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "https://flakehub.com/f/nix-community/disko/*";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence = {
      url = "https://flakehub.com/f/nix-community/impermanence/*";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    srvos = {
      url = "github:nix-community/srvos/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware = {
      url = "https://flakehub.com/f/nixos/nixos-hardware/*";
    };

    # ponytail: own nixpkgs (nixos-unstable-small) — do NOT follow, preserves lantian binary cache hits
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/master";

    deploy-rs.url = "github:serokell/deploy-rs/master";

    # ponytail: Determinate nix — own nixpkgs (no follow) preserves FlakeHub cache hits
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";

    mosh = {
      url = "github:jdrouhard/mosh/patched";
      flake = false;
    };

    # --- development ------------------------------------------------------
    git-hooks = {
      url = "github:cachix/git-hooks.nix/master";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  # NOTE: Nix requires `nixConfig` values to be literals (it refuses thunks), so
  # this list cannot be imported from config.nix. It must stay in sync with
  # `me.extra-substituters` / `me.trusted-public-keys` there, which is what the
  # hosts themselves use (modules/nixos/common-nix-settings.nix).
  nixConfig = {
    extra-substituters = [
      "https://cache.nixos.org?priority=10"
      "https://nix-community.cachix.org?priority=15"
      "https://volodiapg.cachix.org?priority=30"
      "https://cache.numtide.com?priority=20"
      # "https://cache.flakehub.com?priority=20"
      "https://cache.nixos-cuda.org?priority=10"
      #"https://attic.xuyh0120.win/lantian"
      "https://install.determinate.systems"
    ];
    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "volodiapg.cachix.org-1:XcJQeUW+7kWbHEqwzFbwIJ/fLix3mddEYa/kw8XXoRI="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      # "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      #"lantian:EeAUQ+W+6r7EtwnmYjeVwx5kOGEBpjlBfPlzGlTNvHc="
      "determinate.systems:2f5mBvfSEjPpdnsbvY+JnsrWvSAUVM+HxFpYr0WXB44="
    ];
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;

      # ---------------------------------------------------------------------
      # Machine inventory
      # ---------------------------------------------------------------------
      # The single place a machine is declared.

      # Home Manager only: the operating system is not managed by Nix.
      # Each host is configurations/home/<name>.nix.
      homeHosts = {
        msi.system = "x86_64-linux";
        work.system = "x86_64-linux";
        macbook.system = "aarch64-darwin";
      };

      # Full NixOS. Each host is configurations/nixos/<name>/default.nix.
      nixosHosts = {
        home-server.system = "x86_64-linux";
        installer.system = "x86_64-linux";
      };

      # Systems we publish per-system outputs (packages, devShells, checks) for.
      # aarch64-linux has no host here. It is for `nix run` on other computers.
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = lib.genAttrs systems;

      # ---------------------------------------------------------------------
      # nixpkgs instances
      # ---------------------------------------------------------------------
      # Shared with the NixOS modules so that `nixpkgs.config` and the
      # hand-built instances below cannot drift apart.
      nixpkgsConfig = import ./lib/nixpkgs-config.nix;

      pkgsUnstableBySystem = forAllSystems (
        system:
        import nixpkgs-unstable {
          inherit system;
          config = nixpkgsConfig;
        }
      );

      # The repo's own overlay: in-repo packages (packages/), plus selected
      # attributes pulled forward from the newer nixpkgs. See overlays/default.nix.
      mkOverlay =
        system:
        import ./overlays/default.nix {
          inherit flake;
          pkgs-unstable = pkgsUnstableBySystem.${system};
          pkgs-agents = import inputs.nixpkgs-agents {
            inherit system;
            config = nixpkgsConfig;
          };
        };

      # Stable nixpkgs with the repo overlay applied, used by Home Manager and
      # by the `packages` output.
      pkgsBySystem = forAllSystems (
        system:
        import nixpkgs {
          inherit system;
          config = nixpkgsConfig;
          overlays = [ (mkOverlay system) ];
        }
      );

      # ---------------------------------------------------------------------
      # The `flake` argument every module in this repo receives
      # ---------------------------------------------------------------------
      # Carried-over attr from nixos-unified's shape so repo modules stay
      # unmodified: `flake.self + "/x"` works via self.outPath,
      # `flake.inputs.self` is self, and `flake.config.me` comes from config.nix.
      flake = self // {
        inherit self;
        inputs = inputs // {
          inherit self;
        };
        config = import ./config.nix;
      };

      # ---------------------------------------------------------------------
      # Builders
      # ---------------------------------------------------------------------
      mkHome =
        name:
        { system }:
        inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsBySystem.${system};
          extraSpecialArgs = { inherit flake; };
          modules = [
            self.homeModules.default
            ./configurations/home/${name}.nix
          ];
        };

      #   flake         : the attrset above (inputs, self, config.me);
      #   pkgs-unstable : nixpkgs-unstable for this host's system;
      #   overlay       : the repo overlay, applied by common-overlays.nix.
      mkNixos =
        name:
        { system }:
        lib.nixosSystem {
          modules = [
            ./configurations/nixos/${name}/default.nix
            { nixpkgs.hostPlatform = lib.mkDefault system; }
          ];
          specialArgs = {
            inherit flake;
            pkgs-unstable = pkgsUnstableBySystem.${system};
            overlay = mkOverlay system;
          };
        };

      # ---------------------------------------------------------------------
      # Lint / format hooks, shared by `nix flake check` and the dev shell
      # ---------------------------------------------------------------------
      # Hooks that are pure linters/formatters: they run anywhere, including
      # inside the sandbox `nix flake check` builds them in.
      lintHooks = {
        nixfmt.enable = true;
        statix.enable = true;
        deadnix.enable = true;
        actionlint.enable = true;
        shellcheck = {
          enable = true;
          # shellcheck has no zsh support (upstream declines it), so it lints
          # the zsh fragments as sh and reports false positives: SC2148 for
          # files that are sourced, never executed, and SC2034 for variables
          # zsh itself consumes (SAVEHIST, HISTORY_IGNORE).
          excludes = [ "^dotfiles/config/zsh/" ];
        };
        luacheck.enable = true;
        stylua.enable = true;
      };

      mkPreCommit =
        system: hooks:
        inputs.git-hooks.lib.${system}.run {
          src = ./.;
          inherit hooks;
        };

      # What `nix flake check` runs.
      preCommitCheck = forAllSystems (system: mkPreCommit system lintHooks);

      # What the dev shell installs as the actual git hook. `transcrypt` shells
      # out to .git/crypt/transcrypt, which only exists in a real checkout, so it
      # cannot be part of `checks` above.
      preCommitShell = forAllSystems (
        system:
        mkPreCommit system (
          lintHooks
          // {
            transcrypt = {
              enable = true;
              entry = "./transcrypt-hook.sh";
            };
          }
        )
      );
    in
    {
      # --- Module sets ------------------------------------------------------
      homeModules.default = ./modules/home;
      nixosModules.default = ./modules/nixos/default.nix;

      # --- Machines ---------------------------------------------------------
      homeConfigurations = lib.mapAttrs mkHome homeHosts;
      nixosConfigurations = lib.mapAttrs mkNixos nixosHosts;

      # A host's individual packages, flat per package rather than the whole
      # closure. Consumed by `nix-fast-build` in the `ci` justfile recipe: one
      # job per package means it can skip/push per package instead of
      # all-or-nothing on the toplevel activation derivation (which on NixOS
      # also drags in boot/initrd/activation-script derivations that are never
      # worth caching).
      ciPackages =
        let
          flat =
            pkgs: lib.listToAttrs (lib.imap0 (i: pkg: lib.nameValuePair "${toString i}-${pkg.name}" pkg) pkgs);
        in
        lib.mapAttrs (_: home: flat home.config.home.packages) self.homeConfigurations
        // lib.mapAttrs (
          _:
          { config, ... }:
          flat (
            config.environment.systemPackages
            ++ (config.home-manager.users.${flake.config.me.username}.home.packages or [ ])
          )
        ) self.nixosConfigurations;

      # --- Packages ---------------------------------------------------------
      # The wrapped programs (wrappers/) carry their configuration, so they work
      # on any computer that has Nix: `nix run github:volodiapg/nixos-configs#nvim`.
      # The default is the complete terminal.
      # The in-repo packages (packages/) are here so that `nix run .#xinstall`
      # works (the installer ISO relies on it) and so that CI can build them.
      packages = forAllSystems (
        system:
        let
          pkgs = pkgsBySystem.${system};
          wrapped = lib.mapAttrs (
            _: module:
            inputs.nix-wrapper-modules.lib.evalPackage [
              module
              { inherit pkgs; }
            ]
          ) (import ./wrappers);
        in
        import ./packages/default.nix { inherit pkgs; }
        // wrapped
        // {
          default = wrapped.zsh;
          # For the first switch on a new host, before the command is installed.
          inherit (inputs.home-manager.packages.${system}) home-manager;
        }
      );

      # `nix fmt` — same formatter the nixfmt pre-commit hook uses.
      formatter = forAllSystems (system: pkgsUnstableBySystem.${system}.nixfmt-tree);

      # `nix flake check` — runs the hooks and evaluates the NixOS hosts.
      checks = forAllSystems (system: {
        pre-commit = preCommitCheck.${system};
      });

      # --- Remote deployment ------------------------------------------------
      deploy.nodes.home-server =
        let
          system = "x86_64-linux";
          # deploy-rs' own overlay pulls in a source build of deploy-rs; swap in
          # the cached binary from unmodified nixpkgs while keeping its lib.
          pkgs = import nixpkgs { inherit system; };
          deployPkgs = import nixpkgs {
            inherit system;
            overlays = [
              inputs.deploy-rs.overlays.default
              (_self: super: {
                deploy-rs = {
                  inherit (pkgs) deploy-rs;
                  inherit (super.deploy-rs) lib;
                };
              })
            ];
          };
        in
        {
          hostname = "home-server";
          profiles.system = {
            user = "root";
            sshUser = "volodia";
            path = deployPkgs.deploy-rs.lib.activate.nixos self.nixosConfigurations.home-server;
            fastConnection = true;
          };
        };

      # --- Dev shells -------------------------------------------------------
      devShells = forAllSystems (
        system:
        let
          pkgs = pkgsUnstableBySystem.${system};
          check = preCommitShell.${system};
        in
        {
          # Minimal shell for CI: everything `just deploy`/`just ci` needs,
          # nothing else. nix-fast-build shells out to nix-eval-jobs/cachix/
          # nix-output-monitor on demand if they're not already on PATH, but
          # listing them here pins them to this flake's nixpkgs and skips
          # that extra `nix shell` fetch in CI.
          ci = pkgs.mkShell {
            packages = [
              pkgs.just
              pkgs.deploy-rs
              pkgs.nix-fast-build
              pkgs.nix-eval-jobs
              pkgs.nix-output-monitor
              pkgs.cachix
            ];
          };

          default = pkgs.mkShell {
            packages = [
              pkgs.just
              pkgs.nix-fast-build
              pkgs.git
              pkgs.ragenix
              pkgs.deploy-rs
              pkgs.nh
              pkgs.nix-output-monitor
              pkgs.prek
              pkgs.nvd
              pkgs.gum
              pkgs.transcrypt
              pkgs.rsync
              pkgs.openssl
              pkgs.kubectl
              pkgs.k9s
            ]
            ++ check.enabledPackages;
            inherit (check) shellHook;
          };
        }
      );
    };
}
