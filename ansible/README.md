# Ansible

This directory configures Linux and macOS hosts from the macbook.

- Linux hosts run Ubuntu 24.04 LTS or 26.04 LTS with GNOME (`playbooks/linux.yml`).
- `macbook` runs macOS (`playbooks/macos.yml`).

## Profiles

Each Linux host is in exactly one profile group in `inventory/hosts.yml`:

- `personal` (msi): everything. Ubuntu 26.04 LTS or later only. The `personal` role stops the run on an older release.
- `work`: only the shared part. Ubuntu 24.04 LTS or 26.04 LTS.

The shared part is in `inventory/group_vars/linux.yml` and `roles/ubuntu`. It has the CLI and development tools, Docker, kanata, Rex, Brave, Zed and Bitwarden.

The personal part adds `inventory/group_vars/personal.yml` and these roles: `personal` (Tailscale login, `/Games` mount), `syncthing`, `audio`, `nvidia`, `svp`, `freecad_mcp` and `secrets`.

To add packages to one profile, use `profile_apt_packages`, `profile_flatpak_packages` and `profile_apt_repositories` in that profile's group_vars file.

## Add a work host

1. Install Ubuntu 24.04 or 26.04 LTS with GNOME.
2. On the host, install the SSH server: `sudo apt install openssh-server`.
3. On the macbook, copy your key to the host: `ssh-copy-id <user>@<host>`.
4. Add the host under `work` in `inventory/hosts.yml`.
5. On the macbook, run `ansible-playbook playbooks/site.yml --limit <host> -K`.

On work hosts, Ansible adds your keys to `authorized_keys` but keeps the other keys (`ubuntu_ssh_keys_exclusive: false` in `work.yml`).

## Install msi

1. Install Ubuntu 26.04 LTS. Select French as the language, the French keyboard, and "Install third-party software" for the NVIDIA driver.
2. On msi, install the SSH server: `sudo apt install openssh-server`.
3. On the macbook, copy your key to msi: `ssh-copy-id volodia@<msi LAN IP>`.
4. On the macbook, copy the chezmoi configuration: `just copy-chezmoi-toml <msi LAN IP>`.
5. On the macbook, run the playbook: `just msi <msi LAN IP>`. After this step, password login over SSH is off.
6. Reboot msi. The new groups (docker, uinput) and the iTCO_wdt blacklist need a reboot.
7. On msi, apply the dotfiles: `chezmoi init --apply --source ~/Documents/nixos-configs/chezmoi`.
8. Copy the Comic Code font files into `~/.local/share/fonts` on msi. Comic Code is a paid font, so it is not in this repository.

After the first run, msi is on the tailnet. Later runs use `just msi`.

## Package sources

The shared lists are the same for 24.04 and 26.04. A tool that one release does not have in apt comes from another source on both:

- starship: its official install script.
- kanata and lazygit: their GitHub releases (`github_binaries` in `linux.yml`), in `/opt/<name>-<version>` and linked into `/usr/local/bin`.
- stylua and shellharden: built with Ubuntu's `cargo-1.91` package. The plain `cargo` on 24.04 is too old.

The first run is slow, because cargo builds stylua and shellharden from source.

## Nix

`nix_enabled` in `inventory/group_vars/all/main.yml` controls Determinate Nix and `nix_profile_packages`. On Linux, Nix only installs devenv, nixd and nixfmt.

## Upgrades

`apt upgrade` and `flatpak update` keep most packages current. These entries name a fixed version, so you change them by hand:

- The Kubernetes minor version in the `kubernetes` repository URL.
- The `.deb` URLs in `apt_debs` (T3 Code, k9s).
- The versions in `github_binaries` (kanata, lazygit). A new kanata version runs after the next reboot.
- `svp_archives` in `roles/svp/defaults/main.yml`.
