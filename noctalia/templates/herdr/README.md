# Noctalia → herdr theme template

Regenerates herdr's colors from the active [Noctalia](https://noctalia.dev)
palette, so the terminal workspace manager follows the shell theme (and the
wallpaper, when the palette source is `wallpaper`).

## Why there is a hook

Most Noctalia templates drop a whole file into a themes directory. herdr has no
themes directory and no include directive — its only colour knob is a
`[theme.custom]` table inside `~/.config/herdr/config.toml`, the same file that
holds keybindings, terminal and UI settings. Overwriting that file would destroy
the rest of the config.

So the template renders a fragment to `~/.config/herdr/noctalia-theme.toml`, and
`apply.sh` splices it into `config.toml` between markers:

```toml
# >>> noctalia theme - generated, do not edit >>>
[theme.custom]
...
# <<< noctalia theme <<<
```

Properties of the merge:

- **Idempotent** — a previous generated block is replaced, not appended.
- **First run removes the hand-written `[theme.custom]`.** Two tables of the
  same name is a TOML duplicate-key error, so the old block has to go. A
  one-time snapshot is kept at `~/.config/herdr/config.toml.pre-noctalia`.
- **Appended last**, so the table runs to end-of-file and cannot swallow the
  sections that follow it.
- **Written through the path**, so a `config.toml` that symlinks into this
  dotfiles repo stays a symlink.
- **Validated** with `herdr config check`; a config that fails to parse is
  rolled back and the hook exits non-zero.
- **Reloads every running session** (`herdr session list`, then
  `herdr server reload-config` against each one's socket). A bare
  `reload-config` would only reach the default session, so named sessions
  would keep the old colors until restarted.
- `PATH` gains `~/.local/bin` — herdr installs itself there, and Noctalia is
  started from niri's `spawn-at-startup` without it.

## Token mapping

| herdr | Noctalia |
| ----- | -------- |
| `panel_bg` / `sidebar_bg` | `surface` |
| `surface_dim` | `surface_container_lowest` |
| `surface0` / `surface1` | `surface_container_low` / `surface_container` |
| `active_row_bg` / `selection_bg` | `surface_container_high` / `surface_container_highest` |
| `overlay0` / `overlay1` | `outline_variant` / `outline` |
| `text` / `subtext0` | `on_surface` / `on_surface_variant` |
| `accent` | `primary` |
| `red` / `peach` | `error` / `tertiary` |
| `green` `yellow` `blue` `teal` `mauve` | `terminal_normal_*` |

herdr 0.9.5 has 19 tokens and all of them are set. A token left out falls back
to the base theme, which is Catppuccin Mocha whatever the palette mode, so a
missing one shows up as a dark patch in light mode. That is what happened to
the sidebar's focused row before `active_row_bg` was added. After a herdr
upgrade, compare against the `[theme.custom]` example in `herdr`'s default
config.

The ANSI-ish accents deliberately reuse the palette's terminal colors so herdr
matches kitty. Note some palettes map several roles to nearby colors — with a
warm palette, `peach` and `green` can land on the same value.

## herdr-app

The same template also themes herdr-app (the desktop app). herdr-app does have
a themes directory, so this output needs no hook: `herdr-app.json` renders
straight to `~/.config/herdr-app/themes/noctalia.json`, and
`~/.config/herdr-app/settings.json` selects it with `"theme": "noctalia"`. The
app reloads the file live.

| herdr-app | Noctalia |
| --------- | -------- |
| `background` / `foreground` / `cursor` | `terminal_background` / `terminal_foreground` / `terminal_cursor` |
| `selection` | `terminal_selection_bg` |
| `ansi[0..15]` | `terminal_normal_*`, then `terminal_bright_*` |
| `colors.accent` / `colors.accent_foreground` | `primary` / `on_primary` |
| `colors.border` | `outline_variant` |

herdr-app derives its other panel colors from these. Noctalia's catalog also
ships `herdr` and `herdr-app` community templates that write to the same
paths; keep both out of `community_ids` so they don't race these.

## Install

Nothing to link. Both entries are declared as **user templates** in
`~/.dotfiles/noctalia/config.toml`, and being declared there is what enables
them:

```toml
[theme.templates.user.herdr-dotfiles]
input_path  = "~/.dotfiles/noctalia/templates/herdr/herdr.toml"
output_path = "$XDG_CONFIG_HOME/herdr/noctalia-theme.toml"
post_hook   = "bash ~/.dotfiles/noctalia/templates/herdr/apply.sh"

[theme.templates.user.herdr-app-dotfiles]
input_path  = "~/.dotfiles/noctalia/templates/herdr/herdr-app.json"
output_path = "$XDG_CONFIG_HOME/herdr-app/themes/noctalia.json"
```

Apply manually with `noctalia msg templates-apply`; Noctalia also re-runs it on
every palette or theme-mode change.

This folder used to be symlinked into
`~/.local/state/noctalia/community-templates/herdr` and listed in
`community_ids`. That stopped being safe once the catalog gained its own `herdr`
template. Noctalia downloaded the catalog's `herdr-colors.toml` through the
link into this repo, and on 2026-12-16 it logged `file 'apply.sh' is untracked
in the cache; skipping upstream update`: it was trying to overwrite this
folder's files with the catalog's.
