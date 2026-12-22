# Nixdotfiles

NixOS 26.11 configuration for `ms02` (`mjli`) and `nix-darwin` 26.11 configuration for Apple Silicon macOS `macbook` (`snuffred`), sharing Home Manager dotfiles across both machines.
Edit this repository as your normal user. One rebuild applies both system and
personal settings; only activation uses `sudo`.

## Layout

Two levels: **system** (`modules/`, NixOS or nix-darwin) and **user** (`home/`,
Home Manager). Settings shared by both machines and platform-only settings live
in the same files; platform-only parts are marked with `lib.mkIf isLinux` /
`isDarwin` (or `lib.optionals` for package lists).

```text
flake.nix                 inputs and the two hosts
hosts/                    one directory per machine: identity, hardware, users
  ms02/                   NixOS server (+ backup, zosima, hardware-configuration, disko, authorized_keys)
  macbook/                Apple Silicon macOS
modules/                  system level
  common.nix              both: nix settings, minimal packages, Home Manager wiring
  nixos.nix               NixOS: admin tools, docker/libvirt, postgresql, nix-ld, desktop-commander
  darwin.nix              nix-darwin: homebrew casks, postgresql, fonts
home/                     user level (Home Manager), the same entry for both hosts
  default.nix             user settings: shared, then Linux-only, then macOS-only
  packages.nix            every user package: shared, Linux-only, macOS-only lists
  neovim.nix, zsh.nix     one file per program, with the tools it needs
  files/                  raw dotfiles linked into $HOME (nvim, gitconfig, ...)
```

A host imports one platform module (`modules/nixos.nix` or `modules/darwin.nix`)
and points its user at `home/`.

## Where to edit

| Change | File |
| --- | --- |
| Dependency sources and host wiring | `flake.nix` |
| `ms02` machine name, networking, SSH access, user, boot, `/srv` directories | `hosts/ms02/default.nix` |
| `ms02` SSH public keys | `hosts/ms02/authorized_keys` |
| `ms02` nightly backup: what is saved, when, how long | `hosts/ms02/backup.nix` |
| `ms02` Zosima agent on Telegram, with its model gateway and database | `hosts/ms02/zosima.nix` |
| `macbook` platform, user, state version | `hosts/macbook/default.nix` |
| Both: Nix features, binary caches, store maintenance, minimal system tools | `modules/common.nix` |
| NixOS: GC schedule, admin tools, Docker/VMs, PostgreSQL, VS Code/browser libraries, Desktop Commander | `modules/nixos.nix` |
| macOS: GC schedule, fonts, Homebrew casks, PostgreSQL | `modules/darwin.nix` |
| Any user package (both, Linux-only or macOS-only), LLM agents | `home/packages.nix` |
| User settings: dotfiles, environment, SSH config (Linux), AeroSpace and shell profile (macOS) | `home/default.nix` |
| Neovim language servers, formatters, linters | `home/neovim.nix` |
| Nix-native Zsh plugins and completion setup | `home/zsh.nix` |
| Static dotfiles (Git, Vim, IdeaVim, AeroSpace) | `home/files/` |
| Neovim options, keymaps, plugins | `home/files/nvim/` |

Rules of thumb: per-user tools go in `home/packages.nix` rather than in system
packages; a tool that exists only to serve one program (for example a Neovim
LSP) lives with that program in `home/<program>.nix`.

`hosts/ms02/hardware-configuration.nix` is the generated hardware configuration.
`hosts/ms02/disko.nix` describes the existing disk layout. Keep those files unless
intentionally changing the machine or reinstalling it. Normal rebuilds do not
format disks.

## Edit and apply

```bash
cd ~/Nixdotfiles
# Edit the appropriate files in your editor.
# Stage newly created files so Nix can see them:
git add <new-file>

./rebuild          # Build only; no sudo and no activation.
./rebuild switch   # Build and apply; uses sudo only for privileged operations.
```

Before building, the helper fetches and fast-forwards to the branch's upstream,
so each host builds on what the other one pushed. It stops if the local branch has
diverged from it, and warns about unpushed commits and an uncommitted `flake.lock`.
Set `REBUILD_NO_PULL=1` to skip this, e.g. when offline.

The helper automatically detects Linux (`ms02`) vs macOS (`macbook`) and locates
this repository even when invoked from another directory. On NixOS it also accepts
`test` and `boot`; on macOS it accepts `build`, `switch`, and `check` (and bootstraps
`nix-darwin` automatically on first run). Home Manager runs as part of the system
rebuild; no separate `home-manager switch` command is needed.

The equivalent standard commands are:

```bash
# NixOS (ms02)
nixos-rebuild build --flake ~/Nixdotfiles#ms02
nixos-rebuild switch --flake ~/Nixdotfiles#ms02 --sudo

# macOS (macbook)
darwin-rebuild build --flake ~/Nixdotfiles#macbook
sudo darwin-rebuild switch --flake ~/Nixdotfiles#macbook
```

Nothing needs to be copied back to `/etc/nixos`. Always use this flake path or the
helper: a bare `sudo nixos-rebuild switch` still reads the old `/etc/nixos` copy.

Edit the source files here, then rebuild. Home Manager creates read-only links for
managed files in your home directory. Neovim's `lazy-lock.json` stays writable and
machine-local; lazy.nvim still manages its plugins.

## Add a package

| Where it is needed | File |
| --- | --- |
| For your user, on both machines | `home/packages.nix`, first list |
| For your user, Linux or macOS only | `home/packages.nix`, the `isLinux` or `isDarwin` list |
| System-wide on both (also for root) | `modules/common.nix` |
| System-wide on NixOS (admin and hardware tools) | `modules/nixos.nix` |
| A macOS GUI app | `modules/darwin.nix`, `homebrew.casks` |
| Only as a Neovim dependency | `home/neovim.nix` |

Add an LLM agent to the agents list in `home/packages.nix`, for example
`agents.opencode2` (already included).

Codex and OpenCode use `numtide/llm-agents.nix` and the Numtide binary cache. Keep
that input's own Nixpkgs pin; overriding it can prevent use of cached builds.

## Update versions deliberately

The lockfile pins the dependencies. Ordinary rebuilds reuse those versions.
From this directory:

```bash
nix flake update llm-agents       # Update the LLM agent input.
# Or, when you want to update the system and Home Manager inputs:
nix flake update nixpkgs home-manager
./rebuild
./rebuild switch
```

Review and commit `flake.lock` with your configuration changes. Keep the state
versions as they are: `home.stateVersion` and ms02's `system.stateVersion` stay at
`26.05`, and the macbook's nix-darwin `system.stateVersion` stays at `6`. They
describe the original installation and are not package-version selectors.

## Check and save changes

```bash
nix flake check --no-build
nix fmt            # Formats every Nix file with nixfmt.
./rebuild

git add <changed-files>
git commit -m "Describe the configuration change"
git push origin main
```

To undo an applied generation, use `sudo nixos-rebuild switch --rollback` on ms02
or `sudo darwin-rebuild --rollback` on the macbook.
Revert the corresponding source change with Git before the next rebuild.

## Format Nix in VS Code

The NixIDE extension (`jnoortheen.nix-ide`) runs in the VS Code Remote-SSH
extension host. `nixd` and `nixfmt` are installed on both hosts by
`modules/common.nix`. This repository does not ship VS Code settings;
to use `nixd` and format on save, add this to your VS Code settings (or to a
`.vscode/settings.json` in this repository):

```json
{
  "nix.enableLanguageServer": true,
  "nix.serverPath": "nixd",
  "nix.serverSettings": {
    "nixd": { "formatting": { "command": ["nixfmt"] } }
  },
  "[nix]": {
    "editor.defaultFormatter": "jnoortheen.nix-ide",
    "editor.formatOnSave": true
  }
}
```

- Format the current file: `Shift+Alt+F` (or **Format Document** from the
  Command Palette).
- To disable format-on-save, remove `editor.formatOnSave` from the `[nix]`
  section.
- The editor and `nix fmt` both use `nixfmt`, so their output matches.

## Migration

This repository was assembled from the working `/etc/nixos` configuration on
2026-11-09, preserving package pins, storage, networking, services, SSH access,
and the Home Manager integration. The old configuration remains available there;
a separate timestamped copy is under `~/.local/state/nixdotfiles/backups/`.

Git, Vim, and Neovim settings were copied from `MJLiiii/dotfiles` at
`ac7676ca36fcebe152bf605edcb3c81d853c899a`, including the already-applied NixOS
Neovim adaptations. This repository now owns these Linux settings directly; it
does not fetch or patch the other dotfiles repository during builds.

The unused `nixpkgs-unstable` input and old `codex-bin.nix` fallback were omitted.
Private SSH keys, application credentials, and Desktop Commander pairing data
remain in their existing locations outside this repository.
