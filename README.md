# nixos-configs

My computers, in one repository:

- [Home Manager](https://nix-community.github.io/home-manager/) sets up my user account on Ubuntu and macOS: the shell, the editor, the command line tools, the coding agents and GNOME. Nix does not manage the operating system there.
- [nix-wrapper-modules](https://nix-community.github.io/nix-wrapper-modules/) packs the large programs together with their configuration, so they also run on a computer that is not mine.
- Ansible ([`ansible/`](ansible/README.md)) sets up what needs root on Ubuntu and macOS: drivers, services and graphical programs.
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
| `msi` | Ubuntu GNOME | Home Manager and Ansible | `personal`, `gnome` |
| `work` | Ubuntu GNOME | Home Manager and Ansible | `work`, `gnome` |
| `macbook` | macOS | Home Manager and Ansible | `personal` |
| `home-server` | NixOS | Headless laptop: NAS, k3s, restic backups | |
| `installer` | NixOS | Bootable installer ISO | |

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

configurations/nixos/   home-server and the installer ISO
modules/nixos/          NixOS modules for them
secrets/                agenix secrets for them
overlays/, packages/    in-repo packages, and the coding agents from nixpkgs-unstable
ansible/                system setup of the Ubuntu and macOS hosts
kubernetes/             manifests for the k3s workloads
docs/                   runbook, references and the notes of past migrations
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
| `base` | zsh, tmux, Neovim, Git, SSH, and tools for Python, Go, Kubernetes and shell scripts. The next two import it. |
| `personal` | Claude Code, caveman, and the mpv and 3D printing settings |
| `work` | OpenCode and caveman |
| `gnome` | Pop Shell, the panel at the bottom, shortcuts, and the settings of Zed, kitty and Rex |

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
| `~/.config/git/local` | Git settings of one host, such as the work email and signing key |
| `~/.ssh/config.d/*.conf` | SSH hosts of one host |
| `~/.config/opencode/opencode.json` | OpenCode models and keys. OpenCode merges it with `wrappers/opencode.nix`. |
| `~/.envvars.sh` | Secret environment variables. Ansible writes it. |

## Wrappers

Each file in `wrappers/` is a module for nix-wrapper-modules. The flake exposes the result as a package, which reads its configuration from the Nix store. On my hosts, the module option `portable = false` makes the same program read its usual place in `$HOME`, which is a link to the checkout.

A host can change a wrapped program with the options of its wrapper. For example, this adds an MCP server to Claude Code:

```nix
wrappers.claude.mcpConfig.example = {
  command = "example-mcp";
};
```

## Install a host

1. Set up the operating system with Ansible ([`ansible/README.md`](ansible/README.md)). This also installs Nix. On a computer without Ansible, install [Determinate Nix](https://docs.determinate.systems/) by hand.
2. For a new host, add it to `homeHosts` in `flake.nix` and create `configurations/home/<host>.nix`. If the user name is not `volodia`, set `home.username` in that file.
3. Clone the repository on the host:

   ```sh
   git clone https://github.com/VolodiaPG/nixos-configs.git ~/Documents/nixos-configs
   cd ~/Documents/nixos-configs
   ```

4. Activate the configuration. A file that is in the way is renamed to `<file>.backup`:

   ```sh
   nix run .#home-manager -- switch --flake .#<host> -b backup
   ```

5. On a work host, create `~/.config/git/local` with your work identity:

   ```ini
   [user]
     email = me@work.example
     signingKey = ~/.ssh/id_work.pub
   ```

6. Log out and log in again. GNOME Shell only finds new extensions at login.
7. Sign in to the coding agent: run `claude` once, or `opencode auth login`.

### GNOME

Pop Shell starts with tiling off. Press Super+Y to turn it on. GNOME remembers the choice.

Ubuntu's dock and desktop icons are off. To start a program, press Super and type its name.

To add an extension, add it to the list in a host or profile file:

```nix
my.gnome.extensions = [ pkgs.gnomeExtensions.vitals ];
```

Home Manager owns the list of enabled extensions, so it turns off an extension that you enabled by hand.

### Plugins of the coding agents

Claude Code and OpenCode have the same plugins: rtk, codegraph, caveman and simple-english. They also read the same instructions, from `dotfiles/claude/CLAUDE.md`.

To add a plugin, add it in two places: `dotfiles/claude/settings.json` for Claude Code, and `wrappers/opencode.nix` for OpenCode.

### T3 Code

T3 Code finds `claude` or `opencode` on PATH. To run the agent through caveman, set the binary path of the provider to `claude-custom` or `opencode-custom` in the settings of T3 Code. The first time, start that command in a terminal: caveman then downloads its programs.

### A host that used chezmoi

Before the first switch, run these two commands. The first one removes Nix packages that Home Manager also installs, because the switch fails if both are there. The second one removes the hooks of caveman from `~/.claude/settings.json`. If a package or a hook does not exist, continue.

```sh
nix profile remove devenv nix-direnv nixd
caveman disable claude
```

The switch replaces the files that chezmoi wrote. Move `~/.claude/skills/plain-user-text.backup` to another place, because Claude Code reads it as a second skill. When everything works, you can remove what is left. Programs from Nix come first on PATH, so these files do no harm, except `~/.local/bin/claude` on a host without Claude Code.

```sh
find ~ -maxdepth 5 -name '*.backup' -not -path '*/Documents/*'   # look at these before you delete them
rm -r ~/.config/chezmoi ~/.config/zsh ~/.config/tmux/plugins
rm ~/.local/bin/{chezmoi,claude,openrouter-credits,tmux-session-color}
```

On Ubuntu, Ansible does not remove the packages that are no longer in its lists. Remove them with `apt` and `npm` if you want. `/usr/bin/claude-custom` and `/usr/bin/opencode-custom` are also from an earlier version.

## Everyday commands

`nix develop` (or direnv) provides the tools, and [`just`](justfile) runs everything. `just --list` shows all recipes.

```sh
just home msi         # build and activate a Home Manager host
just home-build msi   # build it, do not activate

just deploy           # deploy home-server over SSH (deploy-rs)
just installer        # build the installer ISO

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
just option home-server my.impermanence.fsType   # print one evaluated option
just repl home-server                            # nix repl with config, options and pkgs
just trace home-server                           # evaluate with a full stack trace
```

Because the NixOS hosts run a `post-build-hook`, failed cachix pushes are in `/var/log/nix-push-hook.log`, not in the build output.

## Secrets

The secrets of home-server are [agenix](https://github.com/ryantm/agenix) files in `secrets/`, declared in `secrets/secrets.nix` and wired by `secrets/nixos.nix` and `secrets/home-manager.nix`.

```sh
just secret-edit          # pick one from a menu and edit it
just secret-new NAME.age  # create a new one
```

The Ansible hosts use ansible-vault. A few files are encrypted in the tree with [transcrypt](https://github.com/elasticdog/transcrypt): see `.gitattributes` and the transcrypt pre-commit hook.

## CI

- `deploy.yaml`: on a push to `main`, deploy `home-server`, and push the packages of `msi` and `home-server` to cachix.
- `ansible.yaml`: lint the playbooks.
- `installer-iso.yaml`: build the installer ISO.

GitHub does not run the workflows in `.github/workflows-disabled/`.

## Further reading

- [`docs/runbook.md`](docs/runbook.md): manual recovery procedures.
- [`docs/references.md`](docs/references.md): prior art and documentation links.
