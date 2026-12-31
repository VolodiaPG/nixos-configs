# nixos-configs

My computers, in one repository:

- [Home Manager](https://nix-community.github.io/home-manager/) sets up my user account on Ubuntu and macOS: the shell, the editor, the command line tools, the coding agents and GNOME. Nix does not manage the operating system there.
- [nix-wrapper-modules](https://nix-community.github.io/nix-wrapper-modules/) packs the large programs together with their configuration, so they also run on a computer that is not mine.
- `home-server` is a full NixOS host.

## Use it on any computer

The computer only needs Nix. The programs do not read or change the configuration files in your home directory, but they write their history, cache and state there as usual.

```sh
nix run github:volodiapg/nixos-configs            # the complete terminal: zsh, nvim, tmux and the tools
nix run github:volodiapg/nixos-configs#nvim       # only Neovim
nix run github:volodiapg/nixos-configs#tmux
nix run github:volodiapg/nixos-configs#claude     # Claude Code with my hooks, plugins and MCP server
nix run github:volodiapg/nixos-configs#opencode
```

## Machines

| Host | System | Setup | Profiles |
| --- | --- | --- | --- |
| `msi` | Ubuntu GNOME | Home Manager | `personal`, `gnome` |
| `work` | Ubuntu GNOME | Home Manager | `work`, `gnome` |
| `macbook` | macOS | Home Manager | `personal` |
| `home-server` | NixOS | Headless laptop: NAS, k3s, restic backups | |

The top of [`flake.nix`](flake.nix) declares the hosts (`homeHosts` and `nixosHosts`).

## Layout

```
flake.nix               inputs, hosts, packages
config.nix              my name, user name, SSH keys, caches, tailnet

profiles/               lists of modules to turn on: base, personal, work, gnome
configurations/home/    one file per Home Manager host: its profiles and exceptions
modules/home/           Home Manager modules, one `my.<name>.enable` option each
wrappers/               programs wrapped with their configuration
dotfiles/               the configuration files
  config/<name>         linked to ~/.config/<name>
  claude/               linked into ~/.claude

configurations/nixos/   home-server
modules/nixos/          NixOS modules for it
secrets/                agenix secrets for it
overlays/, packages/    in-repo packages, and the coding agents from nixpkgs-unstable
kubernetes/             manifests for the k3s workloads
docs/                   runbook
```

## Profiles

A profile turns modules on. A host selects its profiles and can change the result:

```nix
# configurations/home/msi.nix
{
  imports = [
    ../../profiles/personal.nix
    ../../profiles/gnome.nix
  ];
  my.slicers.enable = false; # not on this host
}
```

| Profile | What it adds |
| --- | --- |
| `base` | zsh, tmux, Neovim, Git, SSH, and tools for Python, Go, Kubernetes and shell scripts, and topgrade, which also pulls this repository and applies it. The next two import it. |
| `personal` | Claude Code, caveman, and the mpv and 3D printing settings |
| `work` | OpenCode, caveman and Brave Origin |
| `gnome` | Pop Shell, the panel at the bottom, shortcuts, and the settings of Zed, kitty, Rex and kanata |

To add a module, create `modules/home/<name>.nix` with a `my.<name>.enable` option, add it to the imports in `modules/home/default.nix`, and turn it on in a profile.

## Dotfiles

Home Manager links each file to `dotfiles/` in the checkout of this repository, not to a copy. So you can edit a file on either side: the change applies immediately and shows in `git diff`. You only need `just home <host>` again when you add a file or change a `.nix` file.

There are two exceptions, which are copies. After you edit one of them in `dotfiles/`, run `just home <host>` again:

- `~/.ssh/config`, because ssh refuses a file that the group can write.
- `~/.config/karabiner/karabiner.json`, because macOS does not let Karabiner read `~/Documents`. If you change something in the Karabiner window, copy this file to `dotfiles/config/karabiner/` before the next switch. If you do not, the switch puts the old settings back and renames your file to `karabiner.json.backup`.

The checkout must be in `~/Documents/nixos-configs`. If it is in another place, set `my.checkout` in the host file.

These files stay on the host and are not in this repository, which is public:

| File | Content |
| --- | --- |
| `~/.config/nixos-configs/local.nix` | [Variables](#variables) of one host, such as the work email and the proxy |
| `~/.config/git/local` | Other Git settings of one host |
| `~/.ssh/config.d/*.conf` | SSH hosts of one host |
| `~/.config/opencode/opencode.json` | OpenCode models and keys. OpenCode merges it with `wrappers/opencode.nix`. |
| `~/.envvars.sh` | Secret environment variables. zsh reads it. |

## Light and dark

The programs follow the light or dark setting of macOS and GNOME, with Catppuccin Latte or Mocha. kitty and Zed read the setting from the system. The programs in the terminal follow the terminal:

- tmux and Neovim change when the terminal reports a change.
- The prompt uses the colors of the terminal.
- fzf, glow, gh and difftastic get their colors from [`35-theme.zsh`](dotfiles/config/zsh/35-theme.zsh), which asks the terminal at each prompt. So after a change, they are right from the next prompt.

## Variables

[`config.nix`](config.nix) has my variables: the user name, the name and email for Git, the SSH key, the proxy and the caches. Every module reads them from there, as `flake.config.me`.

A host can replace any of them in one file that is not in this repository, `~/.config/nixos-configs/local.nix`. A work host needs it:

```nix
{
  username = "me";
  name = "My Name";
  email = "me@work.example";
  sshKey = "id_ecdsa";
  proxy = {
    url = "http://proxy.example:3128";
    noProxy = [
      "localhost"
      "127.0.0.1"
      ".example"
    ];
  };
}
```

After a change, run `just home <host>`. Nix reads this file only with `--impure`, which `just home` and `just home-build` pass.

## Wrappers

Each file in `wrappers/` is a module for nix-wrapper-modules. The flake exposes the result as a package, which reads its configuration from the Nix store. On my hosts, the module option `portable = false` makes the same program read its usual place in `$HOME`, which is a link to the checkout.

A host can change a wrapped program with the options of its wrapper. For example, this adds an MCP server to Claude Code:

```nix
wrappers.claude.mcpConfig.example = {
  command = "example-mcp";
};
```

## Install a host

1. Prepare the operating system.
   - If the host is behind a proxy, set up the [proxy](#proxy) first.
   - Install [Determinate Nix](https://docs.determinate.systems/).
   - On Ubuntu, install Git and zsh, and make zsh your login shell:

     ```sh
     sudo apt install git zsh
     chsh -s /usr/bin/zsh
     ```

2. For a new host, add it to `homeHosts` in `flake.nix` and create `configurations/home/<host>.nix`. If the variables of the host are different, for example the user name, create its [`local.nix`](#variables).
3. Clone the repository on the host:

   ```sh
   git clone https://github.com/VolodiaPG/nixos-configs.git ~/Documents/nixos-configs
   cd ~/Documents/nixos-configs
   ```

4. Activate the configuration. A file that is in the way is renamed to `<file>.backup`:

   ```sh
   nix run .#home-manager -- switch --flake .#<host> --impure -b backup
   ```

5. Log out and log in again. GNOME Shell only finds new extensions at login.
6. Sign in to the coding agent: run `claude` once, or `opencode auth login`.

### GNOME

Pop Shell starts with tiling off. Press Super+Y to turn it on. GNOME remembers the choice.

Ubuntu's dock and desktop icons are off. To start a program, press Super and type its name.

To add an extension, add it to the list in a host or profile file:

```nix
my.gnome.extensions = [ pkgs.gnomeExtensions.vitals ];
```

Home Manager owns the list of enabled extensions, so it turns off an extension that you enabled by hand.

The browser opens on workspace 1, the terminals on 2, T3 Code on 4, and the password manager on 5. This applies to every new window, not only at login. The list is `application-list` in `modules/home/gnome.nix`. It needs the name of the desktop file, which depends on how you installed the program. To find the name, look in these directories:

- `/usr/share/applications`
- `/var/lib/flatpak/exports/share/applications`
- `/var/lib/snapd/desktop/applications`
- `~/.local/share/applications`

### Plugins of the coding agents

Claude Code and OpenCode have the same plugins: rtk, codegraph, caveman and simple-english. They also read the same instructions, from `dotfiles/claude/CLAUDE.md`.

To add a plugin, add it in two places: `dotfiles/claude/settings.json` for Claude Code, and `wrappers/opencode.nix` for OpenCode.

### T3 Code

T3 Code finds `claude` or `opencode` on PATH. To run the agent through caveman, set the binary path of the provider to `claude-custom` or `opencode-custom` in the settings of T3 Code. The first time, start that command in a terminal: caveman then downloads its programs.

### Proxy

The `proxy` [variable](#variables) sets the proxy for zsh, for the programs that start from the desktop, and for Brave Origin. After a change, run `just home <host>`, then log out and log in again.

Two parts do not read it:

- The terminal before the first activation. Set the proxy there by hand:

  ```sh
  export http_proxy=http://proxy.example:3128
  export https_proxy=$http_proxy no_proxy=localhost,127.0.0.1,.example
  ```

- The Nix daemon, which is a system service. After you install Nix, run `sudo systemctl edit nix-daemon.service` and add the proxy:

  ```ini
  [Service]
  Environment=http_proxy=http://proxy.example:3128
  Environment=https_proxy=http://proxy.example:3128
  Environment=no_proxy=localhost,127.0.0.1,.example
  ```

  Then run `sudo systemctl restart nix-daemon.service`.

### Brave Origin

On a host with `my.browser.enable`, Brave Origin comes from Nix. On Ubuntu, it needs two steps with root:

1. Set up the graphics driver. `just home <host>` prints the command to run with `sudo`, and prints it again when the driver needs an update.
2. Allow the sandbox of the browser. Ubuntu 24.04 and later block it for programs from Nix, and the browser then does not start:

   ```sh
   sudo tee /etc/apparmor.d/brave-origin-nix <<'EOF'
   abi <abi/4.0>,
   include <tunables/global>

   profile brave-origin-nix /nix/store/*-brave-origin-*/opt/brave.com/brave-origin/brave flags=(unconfined) {
     userns,
   }
   EOF
   sudo apparmor_parser -r /etc/apparmor.d/brave-origin-nix
   ```

### What Home Manager does not set up

These parts need root, so you install them by hand: the other graphical programs, drivers, Docker, the SSH server, and kanata with its access to `/dev/uinput`. Commit `5c6cf7e` is the last one that has Ansible roles for them, in `ansible/`. You can use them as a source for [system-manager](https://github.com/numtide/system-manager).

## Everyday commands

`nix develop` (or direnv) provides the tools, and [`just`](justfile) runs everything. `just --list` shows all recipes.

```sh
just home msi         # build and activate a Home Manager host
just home-build msi   # build it, do not activate

just deploy           # deploy home-server over SSH (deploy-rs)

just update           # update every input of the flake, on the same NixOS release
just eval-all         # evaluate every host: the fastest "did I break it?"
just check            # lint hooks, and evaluate the NixOS hosts
just fmt              # format the Nix files
```

Nix updates Claude Code and OpenCode with everything else, so run `just update` for a new version. To update only Claude Code, OpenCode and rtk, run `nix flake update nixpkgs-unstable`. This does not change home-server. To update the caveman and simple-english plugins of OpenCode, run `nix flake update caveman simple-english`. Claude Code downloads its own copy of these two.

To move to a new NixOS release, change the number in the URLs of `nixpkgs` and `home-manager` in `flake.nix`, both at the same time. Then run `just update` and `just eval-all`.

If a switch breaks something, go back: `home-manager generations` lists the earlier ones, and each has an `activate` script.

New files must be added to Git (at least `git add -N`) before Nix sees them.

## home-server

Every option that this repository defines is under `my.`. Anything else is an option of NixOS or Home Manager. A few modules have no option of their own and extend a service of NixOS when it is on: `modules/nixos/samba.nix` uses `services.samba.enable`.

Every module receives two extra arguments from `flake.nix`:

| Argument | What it is |
| --- | --- |
| `flake` | `self`, `inputs`, and `config` = [`config.nix`](config.nix) |
| `overlay` | the repo overlay, applied by `common-overlays.nix` |

The Home Manager modules of this host are in `configurations/nixos/home-server/home/`. They are separate from `modules/home/`.

```sh
just option home-server my.backup.paths          # print one evaluated option
just repl home-server                            # nix repl with config, options and pkgs
just trace home-server                           # evaluate with a full stack trace
```

Because the NixOS hosts run a `post-build-hook`, failed cachix pushes are in `/var/log/nix-push-hook.log`, not in the build output.

### Reinstall it

Warning: this erases `/dev/sda`. After the start from a USB stick, the names of the disks can be different, so first make sure with `lsblk` that `/dev/sda` is the system disk. The disk with `/data` is not in [`disk.nix`](configurations/nixos/home-server/disk.nix), so disko does not erase it.

1. Start the computer with the [NixOS minimal ISO](https://nixos.org/download/).
2. Format and mount the system disk:

   ```sh
   export NIX_CONFIG="experimental-features = nix-command flakes"
   sudo -E nix run github:nix-community/disko -- --mode destroy,format,mount \
     --flake github:volodiapg/nixos-configs#home-server
   ```

3. Copy my SSH key to the new disk. agenix needs it to decrypt the secrets, and without them there is no login password:

   ```sh
   sudo mkdir -p /mnt/persistent/home/volodia/.ssh
   sudo cp id_ed25519 id_ed25519.pub /mnt/persistent/home/volodia/.ssh/
   ```

4. Install the system, then restart the computer:

   ```sh
   sudo -E nixos-install --no-root-passwd --flake github:volodiapg/nixos-configs#home-server
   ```

## Secrets

The secrets of home-server are [agenix](https://github.com/ryantm/agenix) files in `secrets/`, declared in `secrets/secrets.nix` and wired by `secrets/nixos.nix` and `secrets/home-manager.nix`.

```sh
just secret-edit          # pick one from a menu and edit it
just secret-new NAME.age  # create a new one
```

## CI

- `deploy.yaml`: on a push to `main`, deploy `home-server`, and push the packages of `msi` and `home-server` to cachix.

## Further reading

- [`docs/runbook.md`](docs/runbook.md): manual recovery procedures.
