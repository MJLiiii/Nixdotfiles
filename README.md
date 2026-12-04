# Nixdotfiles

NixOS 26.11 configuration for `ms02` (`mjli`) and `nix-darwin` 26.11 configuration for Apple Silicon macOS `macbook` (`snuffred`), sharing Home Manager dotfiles across both machines.
Edit this repository as your normal user. One rebuild applies both system and
personal settings; only activation uses `sudo`.

## Where to edit

| Change | File |
| --- | --- |
| Dependency sources and host wiring | `flake.nix` |
| `ms02` machine name, networking, SSH access, user, boot settings, module list | `hosts/ms02/default.nix` |
| `ms02` SSH public keys | `hosts/ms02/authorized_keys` |
| `macbook` nix-darwin settings, fonts, module list | `hosts/macbook/default.nix` |
| `macbook` Homebrew casks | `hosts/macbook/homebrew.nix` |
| `macbook` PostgreSQL | `hosts/macbook/postgresql.nix` |
| Both hosts: Nix features, binary caches, store maintenance | `modules/shared/nix.nix` |
| Both hosts: minimal system tools (Git, Vim, nixd, nixfmt) | `modules/shared/packages.nix` |
| Both hosts: Home Manager integration | `modules/shared/home-manager.nix` |
| `ms02` server tools, hardware utilities, toolchains | `modules/nixos/packages.nix` |
| `ms02` Docker, virtual machines, PostgreSQL, service directories | `modules/nixos/services.nix` |
| `ms02` Remote Desktop Commander | `modules/nixos/desktop-commander.nix` |
| `ms02` VS Code/browser compatibility libraries, graphics, fonts | `modules/nixos/runtime.nix` |
| Shared user tools, LLM agents, Git and Vim dotfiles | `home/common.nix` |
| `ms02` Linux-only Home Manager settings and SSH client config | `home/linux.nix` |
| `macbook` macOS-only Home Manager settings (AeroSpace, Ghostty, IdeaVim, toolchains) | `home/darwin.nix` |
| Neovim language servers, formatters, linters | `home/programs/neovim.nix` |
| Tmux settings | `home/programs/tmux.nix` |
| Nix-native Zsh plugins and completion setup | `home/programs/zsh.nix` |
| Static dotfiles (Git, Vim, IdeaVim, AeroSpace, Ghostty) | `home/files/` |
| Neovim options, keymaps, plugins | `home/files/nvim/` |

Rules of thumb: `modules/shared/` and `home/common.nix` apply to both hosts;
`modules/nixos/` is system-level and ms02-only; per-user tools belong under
`home/` rather than in system packages.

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

Add a tool wanted on both machines to `home/common.nix`; add it to `home/darwin.nix`
or `modules/nixos/packages.nix` when only one machine needs it. Add an LLM agent to
the second list in `home/common.nix`, for example `agents.opencode2` (already
included). Neovim tools belong in `home/programs/neovim.nix`.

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
nix fmt flake.nix hosts/*/*.nix modules/*/*.nix home/*.nix home/programs/*.nix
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
`modules/shared/packages.nix`. This repository does not ship VS Code settings;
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
