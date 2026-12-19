# niri + Noctalia

[Noctalia](https://noctalia.dev) is the shell for this niri setup. It replaced
DankMaterialShell (DMS), which has been removed — `config.kdl` is the single
niri config and pulls in the files here.

## Layout

| File             | Purpose                                  |
| ---------------- | ---------------------------------------- |
| `../config.kdl`  | Main config + startup + layer rules      |
| `binds.kdl`      | Keybinds (Noctalia IPC)                  |
| `colors.kdl`     | Static colour fallbacks + background/shadow |
| `colors-override.kdl` | Tab-indicator colours that beat the generated ones |
| `glass.kdl`      | Glass look overlay: blur, shadows, border (included near the end) |
| `layout.kdl`     | Gaps, border widths, corner radius       |
| `cursor.kdl`     | Cursor theme                             |
| `windowrules.kdl`| Noctalia + misc window rules             |

Everything in this folder is hand-edited. Three files outside it are
*generated* and must not be edited by hand:

| File                          | Written by                                    |
| ----------------------------- | --------------------------------------------- |
| `../noctalia.kdl`             | Noctalia's niri color template                |
| `../glass-colors.kdl`         | Noctalia user template `niri-glass` (`~/.dotfiles/noctalia/templates/niri-glass/`) |
| `../displays-generated.kdl`   | the Noctalia `kevin/displays` plugin          |

`displays-generated.kdl` is the **only** place outputs are configured. niri
resolves an output with `.iter().find()`, so the first matching block wins
outright and later ones are ignored rather than merged — a second hand-written
block for the same monitor silently shadows the generated one instead of adding
to it. That is why the old `outputs.kdl` is gone.

The built-in panel's `mode` is deliberately absent from the generated file:
`niri-refresh-rate.service` owns it and swaps 120 Hz / 60 Hz on AC state. The
plugin's `unmanaged_modes` setting (default `eDP-1`) is what keeps it out.

## Activate

`~/.config/niri` is a symlink to `~/.dotfiles/niri`, so niri already loads
`config.kdl` from here. Nothing to activate — log in via the stock **Niri**
session (`/usr/share/wayland-sessions/niri.desktop`) and Noctalia starts with
it. niri hot-reloads config changes automatically.

Validate any time with:

```sh
niri validate -c ~/.dotfiles/niri/config.kdl
```

## Shell launch & IPC

- Launched via `spawn-at-startup "noctalia" "--daemon"` in `config.kdl`.
- Installed from the CachyOS repo as the `noctalia` package (5.8.0 at the last
  review, 2026-12-16), pulled in by `cachyos-niri-noctalia`. It is the native
  v5 shell, so IPC is **`noctalia msg <command>`**, *not* the old Quickshell
  `qs -c noctalia-shell ipc call` form.
- See everything available with `noctalia msg --help`.
- All Noctalia config lives in `~/.dotfiles/noctalia/`: `config.toml`
  (hand-written) and `settings.toml` (written by the Settings window), each
  symlinked to where Noctalia expects it. `~/.dotfiles/noctalia/README.md`
  lists what is kept and how to restore; `install.sh` there recreates the links.
- After an upgrade, `noctalia config validate` reports renamed or unknown keys
  in both files, and `noctalia plugins lint <dir>` checks the local plugins in
  `~/.dotfiles/noctalia/plugins`.

## Keybinds

| Key             | Action            | Command                                  |
| --------------- | ----------------- | ---------------------------------------- |
`Mod` is Alt here (`mod-key "Alt"` in `config.kdl`).

| Key             | Action            | Command                                  |
| --------------- | ----------------- | ---------------------------------------- |
| `Mod+D`         | App launcher      | `vicinae toggle`                         |
| `Mod+V`         | Clipboard history | `vicinae cmd launch clipboard:history`   |
| `Mod+Escape`    | Overview          | niri `toggle-overview`                   |
| `Mod+A`         | Control center    | `noctalia msg panel-toggle control-center` |
| `Mod+M`         | Session/power     | `noctalia msg panel-toggle session`      |
| `Mod+N`         | Notifications     | `noctalia msg panel-toggle notifications`|
| `Mod+Comma`     | Settings          | `noctalia msg settings-toggle`           |
| `Mod+Y`         | Wallpaper picker  | `noctalia msg panel-toggle wallpaper`    |
| `Mod+P`         | Color picker      | `noctalia msg color-pick`                |
| `Mod+S`, `Print`| Region screenshot | `../scripts/screenshot-edit.sh region` (niri picker, then tensaku) |
| `Mod+G`         | Screen recording  | `noctalia msg plugin noctalia/screen_recorder:service all toggle` |
| `Mod+Ctrl+L`    | Lock              | `noctalia msg session lock`              |
| Volume keys     | Volume + OSD      | `noctalia msg volume-up/down/mute`       |
| Brightness keys | Brightness + OSD  | `noctalia msg brightness-up/down`        |
| Media keys      | Media transport   | `noctalia msg media toggle/next/previous`|

Alt+Tab is niri's own `recent-windows` switcher, not Noctalia's window
switcher. See the comment block at the end of `config.kdl`.

### Not carried over from DMS

- `Mod+Shift+N` notepad: no bind. Noctalia's official `noctalia/notes` plugin
  covers it if wanted (Settings → Plugins).
- `Ctrl+Mod+Delete` process list: still no Noctalia equivalent.

## Theming note

Noctalia's built-in **niri** template is enabled (Settings → Templates) and
writes `../noctalia.kdl` from the active palette. `config.kdl` includes it
after `colors.kdl`, so the generated colours win. `colors.kdl` only keeps the
static Everforest fallbacks plus the properties the template does not set
(background colour, shadow, tab-indicator placement). Anything that must beat
a generated colour goes in `colors-override.kdl`, which comes after it. Under
the glass look, `../glass-colors.kdl` is included after both and wins.
Re-render by hand with `noctalia msg templates-apply`.

## Glass look

The current look is "glass": translucent surfaces over a blurred wallpaper,
square corners everywhere, floating bars, soft shadows, and a palette
solid accent border on the active window. It is spread over the components that
draw something, each in its own file:

| Piece | File |
| --- | --- |
| niri: blur tuning, shadows, gaps, border, no focus ring | `glass.kdl` |
| niri: accent border, hairline edges (from the palette) | `../glass-colors.kdl`, rendered from `~/.dotfiles/noctalia/templates/niri-glass/` |
| Noctalia: translucent bars, panels, toasts; square corners | `~/.dotfiles/noctalia/looks/glass.toml` |
| Noctalia: capsule group opacity 0.45 | `[[bar.*.capsule_group]]` in `~/.dotfiles/noctalia/settings.toml` |
| Ghostty: `background-opacity = 0.95` | `~/.dotfiles/ghostty/config` |
| Vicinae: `opacity`, `material`, `rounding` | `~/.config/vicinae/settings.json` (copy in `~/.dotfiles/vicinae/`) |

**Back to flat:** comment out the two glass includes at the end of
`config.kdl`; in `~/.dotfiles/noctalia/config.toml` point `[include]` at
`looks/flat.toml`, which holds the exact previous values; set the capsule
groups back to `opacity = 1.0`; set Ghostty's opacity back to 1.0 and drop
Vicinae's three keys.

### Who blurs what

Noctalia requests blur for its own surfaces over `ext-background-effect`, and
only where its settings want it (`compositor_blur` on each bar and the dock,
`[shell.panel] transparency_mode` for panels). No niri rule forces
`blur true` on a Noctalia surface. To change Noctalia's blur, change it in
Noctalia.

Windows get blur from niri: `glass.kdl` turns it on for every window. It only
shows where the window is translucent. Tiled windows and the bars use xray, a
single blurred copy of the wallpaper (cheap, and correct, since only wallpaper
is behind them). Floating windows, Noctalia's panels, toasts and dock, and
Vicinae open over other windows, so they get real non-xray blur. niri marks
that experimental: it drops out during open/close animations.

Terminals (Ghostty, and every `local.*` app-id) are the exception: always
xray, even floating, with the wallpaper desaturated (`saturation 0.6`). What
shows through a terminal is a muted wash of colour, never the text of the
window underneath. Ghostty's `background-opacity` (0.95) decides how much of
it shows at all.
