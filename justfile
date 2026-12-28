# Recipes for building, deploying and debugging this flake.
# `just --list` shows them with these comments.

_default:
    @just --list

# --- Home Manager -----------------------------------------------------------

# Build and activate a Home Manager host, e.g. `just home msi`
home host:
    nix run .#home-manager -- switch --flake .#{{ host }} -b backup

# Build a Home Manager host into ./result, without activating it
home-build host:
    nom build .#homeConfigurations.{{ host }}.activationPackage

# --- NixOS ------------------------------------------------------------------

# Build a NixOS host without activating it
build host="home-server":
    nh os build . -H {{ host }}

# Deploy a remote host over SSH (deploy-rs)
deploy node="home-server" *flags:
    deploy .#{{ node }} --skip-checks {{ flags }}

# --- Installer --------------------------------------------------------------

# Build the installer ISO into ./result
installer:
    nom build .#nixosConfigurations.installer.config.system.build.isoImage

# Write the ISO built by `just installer` to a device
installer-burn devpath:
    #!/usr/bin/env bash
    set -euo pipefail
    dd if=$(ls {{ justfile_directory() }}/result/iso/nixos*) of={{ devpath }} bs=8M status=progress

# --- Check / debug ----------------------------------------------------------

# Lint hooks + evaluate every configuration
check:
    nix flake check

# Format every nix file
fmt:
    nix fmt

# Run the pre-commit hooks over the whole tree
lint:
    prek run --all-files

# Evaluate every host, for all systems — the fastest "did I break it?"
eval-all:
    #!/usr/bin/env bash
    set -uo pipefail
    status=0
    names='cs: builtins.concatStringsSep " " (builtins.attrNames cs)'
    for host in $(nix eval --raw --apply "$names" .#homeConfigurations); do
        printf '%-14s ' "$host"
        nix eval --raw ".#homeConfigurations.$host.activationPackage.drvPath" || status=1
        echo
    done
    for host in $(nix eval --raw --apply "$names" .#nixosConfigurations); do
        printf '%-14s ' "$host"
        nix eval --raw ".#nixosConfigurations.$host.config.system.build.toplevel.drvPath" || status=1
        echo
    done
    exit $status

# Evaluate a NixOS host with a full stack trace
trace drv="home-server":
    nix eval --show-trace --raw .#nixosConfigurations.{{ drv }}.config.system.build.toplevel.drvPath

# Print one evaluated option, e.g. `just option home-server my.impermanence.fsType`
option drv path:
    nix eval --json .#nixosConfigurations.{{ drv }}.config.{{ path }}

# Open a repl with a host's config/options/pkgs in scope
repl drv="home-server":
    nix repl .#nixosConfigurations.{{ drv }}

# Build everything a host installs, so the cache is warm (used by CI).
# Targets `ciPackages.<host>` (see flake.nix) — the host's packages
# (home packages, and systemPackages on NixOS) as a flat attrset, not the whole system
# closure, which drags in boot/initrd/activation-script derivations that are
# never worth caching. nix-fast-build gives each package its own
# nix-eval-jobs job, so --skip-cached skips (without downloading) anything
# already sitting in a configured substituter (cache.nixos.org, the cuda
# cache, volodiapg's own cachix, ...), and --cachix-cache streams only the
# packages it actually builds from source straight to volodiapg as they
# finish — no separate "what did we build" bookkeeping/push step needed.
ci host:
    nix-fast-build \
        --nix $(which nix) \
        --nix-build $(which nix-build) \
        --skip-cached \
        --flake ".#ciPackages.{{host}}" \
        --cachix-cache volodiapg

# --- Secrets ----------------------------------------------------------------

# Pick an agenix secret from a menu and edit it
secret-edit:
    #!/usr/bin/env bash
    set -euo pipefail
    cd {{ justfile_directory() }}/secrets
    chosen=$(ls *.age | gum choose --header "Select which secret to edit:")
    ragenix -e "$chosen"

# Create a new agenix secret (declare it in secrets/secrets.nix first)
secret-new filename:
    #!/usr/bin/env bash
    set -euo pipefail
    cd {{ justfile_directory() }}/secrets
    ragenix -e "{{ filename }}"

# --- Maintenance ------------------------------------------------------------

# Update every input. Then run `just home <host>` or `just deploy`.
update:
    nix flake update
