# Ansible

This directory configures Linux and macOS hosts from the macbook. The macbook is the control node: you run every `ansible-playbook` and `just` command below on it, from this directory.

| Host type | Ubuntu release | Playbook |
| --- | --- | --- |
| Work profile | 24.04 LTS or 26.04 LTS | `playbooks/linux.yml` |
| Personal profile (msi) | 26.04 LTS or later | `playbooks/linux.yml` |
| macbook | macOS | `playbooks/macos.yml` |

`playbooks/site.yml` runs both playbooks. Use `--limit` to select one host.

## Profiles

Each Linux host is in exactly one profile group in `inventory/hosts.yml`: `personal` or `work`.

Both profiles get the shared part:

- The packages in `inventory/group_vars/linux.yml`: CLI and development tools, Docker, Rex, kanata, lazygit, starship, rtk, codegraph, T3 Code, Brave, Zed and Bitwarden.
- caveman, with a wrapper that runs the agent through it: `/usr/bin/claude-custom` on personal hosts, `/usr/bin/opencode-custom` on work hosts (`roles/caveman`).
- The system configuration in `roles/ubuntu`: login shell, groups, SSH keys, key-only SSH, Docker, udev rules, kanata and the Rex server.

The personal profile also gets:

- The packages in `inventory/group_vars/personal.yml`: Claude Code, gh, uv, Tailscale, Syncthing, Steam, the NVIDIA container toolkit, audio tools, GIMP, Inkscape, qBittorrent, FileZilla, Signal, Legcord and FreeCAD.
- The roles `personal` (Tailscale login, `/Games` mount), `syncthing`, `audio`, `nvidia`, `svp`, `freecad_mcp` and `secrets`.

The work profile also gets:

- OpenCode (`opencode-ai` from npm), for the in-house models. T3 Code can drive it. Work hosts do not get Claude Code.

When you apply the dotfiles, chezmoi connects codegraph's MCP server to the agents on the host: Claude Code on personal hosts, OpenCode on work hosts.

On a personal host older than Ubuntu 26.04, the `personal` role stops the run. On 24.04, WirePlumber 0.4 ignores the audio configuration without an error.

To add a package to one profile only, add it to a `profile_*` list in `personal.yml` or `work.yml`: `profile_apt_packages`, `profile_apt_repositories`, `profile_flatpak_packages`, `profile_npm_packages` or `profile_upstream_installers`.

## Prepare the macbook

Do these steps once.

1. Install Ansible with Homebrew: `brew install ansible`.
2. Install the collections: `ansible-galaxy collection install -r requirements.yml`.
3. Make sure that the vault password file `~/.config/ansible/vault-pass` exists, with mode `0600`. Every Ansible command fails without it, also on work hosts.

## Install a host

Steps 1 to 4 are on the new host. Steps 5 to 9 are on the macbook, unless the step says otherwise.

1. Install Ubuntu Desktop (GNOME). Use 24.04 LTS or 26.04 LTS for a work host, and 26.04 LTS for a personal host.
2. In the installer, select your language, keyboard and time zone. Ansible does not change them later. For msi, select French and the French keyboard.
3. For a personal host, select "Install third-party software". This installs the NVIDIA driver.
4. After the first boot, install the SSH server: `sudo apt install openssh-server`. Then note the host's LAN IP address: `ip -brief address`.
5. Copy your SSH key to the host: `ssh-copy-id <user>@<LAN IP>`. This also adds the host key to `~/.ssh/known_hosts`.
6. Add the host to `inventory/hosts.yml`, under `personal` or under `work`:

   ```yaml
   work:
     hosts:
       work-laptop:
         ansible_host: <LAN IP or DNS name>
   ```

7. For a personal host, copy your personal SSH key to it. The `freecad_mcp` role clones a repository over SSH with it:

   ```sh
   scp ~/.ssh/id_ed25519 ~/.ssh/id_ed25519.pub <user>@<LAN IP>:.ssh/
   ```

8. Run the playbook. `-K` asks for the sudo password of the host.
   - msi: `just msi <LAN IP>`
   - Any other host: `just linux <host name>`

   The first run takes a long time, because cargo builds stylua and shellharden from source.

   Warning: after this run, the host accepts SSH keys only, and password login over SSH is off. On a personal host, the playbook also replaces the other keys in `~/.ssh/authorized_keys` with yours. A work host keeps its other keys.

9. Reboot the host. The new groups (docker, uinput) and the msi kernel module blacklist need a reboot.
10. On the host, clone this repository and apply the dotfiles:

    ```sh
    git clone https://github.com/VolodiaPG/nixos-configs.git ~/Documents/nixos-configs
    ~/.local/bin/chezmoi init --apply --source ~/Documents/nixos-configs/chezmoi
    ```

    chezmoi asks for your name, user name, email and SSH signing key. Press Enter to keep the personal values. On a work host, type your work email and work signing key.

11. On a personal host, copy the Comic Code font files into `~/.local/share/fonts`. Comic Code is a paid font, so it is not in this repository.
12. Log out and log in again. The Flatpak apps then show in the GNOME app grid.
13. Sign in to the coding agent. On a personal host, run `claude` once. On a work host, set up OpenCode for the in-house models (`opencode auth login`, or its configuration file). Then select the agent in T3 Code.

After the first run, msi is on the tailnet, so later runs use `just msi` with no IP address.

## Update

### Packages on a host

Ubuntu installs security updates by itself (unattended-upgrades). To update everything else, run these commands on the host:

```sh
sudo apt update && sudo apt full-upgrade
flatpak update
sudo npm update -g
cargo-1.91 install --locked stylua shellharden
~/.local/bin/chezmoi upgrade
```

If Nix is on (`nix_enabled`), also run `nix profile upgrade --all`.

`sudo npm update -g` also updates OpenCode on work hosts. On personal hosts, Claude Code updates itself, and `uv self update` updates uv.

starship, rtk and codegraph do not update themselves. To update them, run their install script again. The URLs are in `pkgs_upstream_installers` in `roles/pkgs/defaults/main.yml`. For starship, run:

```sh
curl -fsSL https://starship.rs/install.sh | BIN_DIR=~/.local/bin FORCE=1 sh
```

### Configuration changes

If you change this repository, apply the change:

1. Commit and push the change.
2. On the macbook, run the playbook again: `just msi`, or `just linux <host name>`. The playbook is safe to run again. It only changes what differs.
3. On the host, update the dotfiles: `~/.local/bin/chezmoi update`.

### Pinned versions

These entries name a fixed version, so `apt upgrade` does not update them. To upgrade one, change the version in the file, then run the playbook again:

- The Kubernetes minor version in the `kubernetes` repository URL (`linux.yml`).
- The `.deb` URLs in `apt_debs` (`linux.yml`): T3 Code and k9s.
- The versions and URLs in `github_binaries` (`linux.yml`): kanata and lazygit. A new kanata version runs after the next reboot.
- `svp_archives` in `roles/svp/defaults/main.yml` (personal hosts).

### Ubuntu release upgrade

A work host can go from 24.04 to 26.04. A personal host must stay on 26.04 or later.

1. On the host, run `sudo do-release-upgrade`. It turns off the vendor apt repositories (Rex, Kubernetes, Helm, and Tailscale and NVIDIA on personal hosts).
2. Reboot the host.
3. On the macbook, run the playbook again. It turns the vendor repositories back on and selects the new release where the repository needs it (Tailscale).
4. On the host, run `sudo apt update && sudo apt full-upgrade`.

## Nix

`nix_enabled` in `inventory/group_vars/all/main.yml` controls Determinate Nix and `nix_profile_packages`. On Linux, Nix only installs devenv, nixd and nixfmt. Every other tool comes from apt, a GitHub release, npm, cargo, an install script or Flatpak.
