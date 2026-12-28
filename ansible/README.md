# Ansible

This directory configures the operating system of Linux and macOS hosts from the macbook: what needs root, and graphical programs. [Home Manager](../README.md) configures the user account: the shell, the command line tools, the editor, the coding agents and the GNOME settings. The macbook is the control node: you run every `ansible-playbook` and `just` command below on it, from this directory.

| Host type | Ubuntu release | Playbook |
| --- | --- | --- |
| Work profile | 24.04 LTS or 26.04 LTS | `playbooks/linux.yml` |
| Personal profile (msi) | 26.04 LTS or later | `playbooks/linux.yml` |
| macbook | macOS | `playbooks/macos.yml` |

`playbooks/site.yml` runs both playbooks. Use `--limit` to select one host.

## Profiles

Each Linux host is in exactly one profile group in `inventory/hosts.yml`: `personal` or `work`.

Both profiles get the shared part:

- The packages in `inventory/group_vars/linux.yml`: system tools, Docker, Rex, kanata, T3 Code, Brave, Zed and Bitwarden.
- Determinate Nix, which Home Manager needs (`roles/nix`).
- The system configuration in `roles/ubuntu`: login shell, groups, SSH keys, key-only SSH, Docker, udev rules, kanata and the Rex server.

The personal profile also gets:

- The packages in `inventory/group_vars/personal.yml`: Tailscale, Syncthing, Steam, the NVIDIA container toolkit, audio tools, GIMP, Inkscape, qBittorrent, FileZilla, Signal, Legcord and FreeCAD.
- The roles `personal` (Tailscale login, `/Games` mount), `syncthing`, `audio`, `nvidia`, `svp`, `freecad_mcp` and `secrets`.

The work profile gets nothing more here. The Home Manager profiles with the same names select the coding agent: Claude Code on personal hosts, OpenCode on work hosts.

On a personal host older than Ubuntu 26.04, the `personal` role stops the run. On 24.04, WirePlumber 0.4 ignores the audio configuration without an error.

To add a package to one profile only, add it to a `profile_*` list in `personal.yml` or `work.yml`: `profile_apt_packages`, `profile_apt_repositories` or `profile_flatpak_packages`.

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

   Warning: after this run, the host accepts SSH keys only, and password login over SSH is off. On a personal host, the playbook also replaces the other keys in `~/.ssh/authorized_keys` with yours. A work host keeps its other keys.

9. Reboot the host. The new groups (docker, uinput) and the msi kernel module blacklist need a reboot.
10. On the host, clone this repository and activate the Home Manager configuration. The steps are in ["Install a host"](../README.md#install-a-host).
11. On a personal host, copy the Comic Code font files into `~/.local/share/fonts`. Comic Code is a paid font, so it is not in this repository.
12. Log out and log in again. The Flatpak apps then show in the GNOME app grid.

After the first run, msi is on the tailnet, so later runs use `just msi` with no IP address.

## Update

### Packages on a host

Ubuntu installs security updates by itself (unattended-upgrades). To update everything else, run these commands on the host:

```sh
sudo apt update && sudo apt full-upgrade
flatpak update
```

The programs from Home Manager update with the flake. See ["Everyday commands"](../README.md#everyday-commands).

### Configuration changes

If you change this repository, apply the change:

1. Commit and push the change.
2. On the macbook, run the playbook again: `just msi`, or `just linux <host name>`. The playbook is safe to run again. It only changes what differs.

### Pinned versions

These entries name a fixed version, so `apt upgrade` does not update them. To upgrade one, change the version in the file, then run the playbook again:

- The `.deb` URLs in `apt_debs` (`linux.yml`): T3 Code.
- The version and URL in `github_binaries` (`linux.yml`): kanata. A new kanata version runs after the next reboot.
- `svp_archives` in `roles/svp/defaults/main.yml` (personal hosts).

### Ubuntu release upgrade

A work host can go from 24.04 to 26.04. A personal host must stay on 26.04 or later.

1. On the host, run `sudo do-release-upgrade`. It turns off the vendor apt repositories (Rex, and Tailscale and NVIDIA on personal hosts).
2. Reboot the host.
3. On the macbook, run the playbook again. It turns the vendor repositories back on and selects the new release where the repository needs it (Tailscale).
4. On the host, run `sudo apt update && sudo apt full-upgrade`.

## Nix

`nix_enabled` in `inventory/group_vars/all/main.yml` controls Determinate Nix. Home Manager needs it.
