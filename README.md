# dotfiles

My Apple Silicon Mac and Linux agent VMs use [mise](https://mise.jdx.dev) 2026.11.14 or newer.

## New Mac

Run `xcode-select --install` and wait for it to finish before installing mise.

```sh
curl https://mise.run | sh
~/.local/bin/mise --locked bootstrap \
  --from https://github.com/prichodko/dotfiles.git \
  --from-dir "$HOME/.dotfiles" \
  --config-dir mise --update --yes
```

Open a new login shell and enable the 1Password SSH agent for GitHub and commit signing.

## New VM

From `~/.dotfiles` on the Mac, run `mise bootstrap remote --host <ssh-destination>`. The VM needs passwordless sudo and its own SSH signing key. Sign in on the VM separately.

## Sign in and verify

```sh
cd ~/.dotfiles
gh auth login --git-protocol ssh --web --skip-ssh-key
entire auth login
codex login
claude auth login
mise doctor project
```

## Everyday use

Run these from `~/.dotfiles`. Inspect any file conflicts before continuing.

```sh
mise dot diff                         # Preview managed file changes
mise bootstrap --locked --skip repos  # Apply local edits without pulling
mise run dotfiles:check               # Validate before committing
```

After pushing, update the other machine from a clean `main` branch in `~/.dotfiles`.

```sh
mise bootstrap --locked --update
mise doctor project
```

## Tools and files

- [Global tools](mise/conf.d/core.toml) share a [lockfile](mise/mise.lock). Use `mise upgrade hk` for one tool or `mise -C ~ upgrade` for all. Review the lockfile diff before committing.
- [Shared config](mise.toml) loads with [macOS](mise.macos.toml) or [Linux](mise.linux.toml) settings. Preview package upgrades with `mise bootstrap packages upgrade --dry-run`.
- For a one-off app, run `mise bootstrap packages apply brew-cask:zed`. For project tools, run `mise install` in the project.
- Most [user files](user/) are symlinks. Mise merges Claude, Codex, OpenCode and T3 settings. Removing a shared key leaves the local value in place.
- [Shared instructions](.agents/AGENTS.md) and [skills](.agents/skills/) live in `.agents/`. Codex has [its own instructions](user/common/.codex/AGENTS.md).
