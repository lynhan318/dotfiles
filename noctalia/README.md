# Noctalia: everything lives here

This folder is the single source of Noctalia's configuration. Nothing under
`~/.config/noctalia` or `~/.local/state/noctalia` is hand-maintained any more:
the two config files there are symlinks into this folder, and plugins and
templates are loaded from here by declaration, with no links at all.

## What is kept

| In this folder | Reached by Noctalia as | Written by |
| --- | --- | --- |
| `config.toml` | `~/.config/noctalia/config.toml` (symlink) | you, by hand |
| `settings.toml` | `~/.local/state/noctalia/settings.toml` (symlink) | the Settings window |
| `plugins/herdr`, `plugins/displays` | `path` plugin source `dotfiles`, declared in `config.toml` | you |
| `templates/herdr` | user templates `herdr-dotfiles`, `herdr-app-dotfiles`, declared in `config.toml` | you |
| `templates/niri-glass` | user template `niri-glass` → `niri/glass-colors.kdl` | you |
| `looks/glass.toml`, `looks/flat.toml` | `[include]` in `config.toml`; one at a time | you |
| `install.sh` | recreates the two symlinks | — |

The look in use is glass. `../niri/noctalia/README.md` ("Glass look") lists
every file it touches, and how to switch back to flat.

Files elsewhere in the repo that belong to the same setup:

- `../wallpapers/`: every wallpaper path in `settings.toml` points here.
- `../niri/`: the niri side (binds, layer rules, the generated `noctalia.kdl`
  colours). See `../niri/noctalia/README.md`.

`settings.toml` loads last and wins over `config.toml`. Both symlinks were
tested: Noctalia writes `settings.toml` through the link (it stays a link), and
it never rewrites anything under `~/.config/noctalia/`.

## What is deliberately not kept

| Path | Why |
| --- | --- |
| `~/.local/state/noctalia/state.toml` | internal UI state (applied templates, panel toggles). Upstream leaves it out of support reports because it can hold private runtime data |
| `clipboard/`, `notification_history.enc` | personal data, encrypted with a key from Secret Service |
| `recently_used.json`, `usage_counts.json`, `screen_time.json` | usage statistics |
| `plugins/sources/`, `plugins/materialized/`, `community-templates/`, `community-palettes/` | caches Noctalia re-downloads by itself |
| calendar credentials, storage key | held by Secret Service, not by Noctalia's files |
| `~/.cache/noctalia/` | cache |

Official and community plugins (`noctalia/screen_recorder`, `8bury/mini-docker`,
`8bury/lid-guard`) are not vendored. `settings.toml` records that they are
enabled, and `config.toml` declares their sources, so Noctalia fetches them on
first start. Their versions are not pinned: a restore gets whatever version
the catalog has on that day.

## Restore on a new machine

1. Clone this repo to `~/.dotfiles` (the paths in `config.toml` and
   `settings.toml` assume it, and the user `kevin`).
2. Install the packages (CachyOS repo): `noctalia`, `noctalia-greeter`,
   `cachyos-niri-noctalia`. The repo's plugins and binds also call `niri`,
   `ghostty`, `herdr` (in `~/.local/bin`), `vicinae` and `tensaku`.
3. `ln -sfn ~/.dotfiles/niri ~/.config/niri`
4. `~/.dotfiles/noctalia/install.sh`. It backs up any real file it replaces
   as `*.pre-dotfiles.<timestamp>`, and marks first-run setup done so the
   wizard doesn't overwrite the restored settings.
5. Log in to the niri session. Noctalia starts and downloads the enabled
   official/community plugins.
6. `noctalia config validate` should report no warnings.

Checked on 2026-12-16 by running `install.sh` against empty
`XDG_CONFIG_HOME`/`XDG_STATE_HOME` folders. `noctalia config export` then gave
the same 364 lines as on this machine.

## Day to day

- Change things in the Settings window as usual. The change lands in
  `settings.toml` here; review it with `git diff noctalia/settings.toml` and
  commit what you want to keep. Some keys move on their own, such as
  `[wallpaper.last]` and the per-monitor wallpaper paths.
- Settings you want to document belong in `config.toml`, with a comment.
  Noctalia removes a `settings.toml` key that ends up equal to the
  `config.toml` value, so moving a value across is just: write it in
  `config.toml`, then delete it from `settings.toml`.
- **The repo is public.** Whatever the Settings window writes (locations,
  monitor names, paths) is published on the next push.
- After a Noctalia upgrade: `noctalia config validate`, and
  `noctalia plugins lint plugins/herdr plugins/displays`.
