#!/usr/bin/env bash
# Point Noctalia at this repo. Safe to re-run: links that are already right are
# left alone, and a real file in the way is moved aside, never deleted.
#
#   ~/.config/noctalia/config.toml         -> noctalia/config.toml    (hand-written)
#   ~/.local/state/noctalia/settings.toml  -> noctalia/settings.toml  (Settings window)
#
# Plugins and the herdr templates need no links: config.toml declares
# noctalia/plugins as a `path` plugin source and the templates as user
# templates. See README.md for what is and is not kept here.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/noctalia"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/noctalia"
STAMP="$(date +%Y%m%d-%H%M%S)"

link() {
    local target="$1" path="$2"
    mkdir -p "$(dirname "$path")"
    if [ -L "$path" ] && [ "$(readlink "$path")" = "$target" ]; then
        echo "ok      $path"
        return
    fi
    if [ -e "$path" ] && [ ! -L "$path" ]; then
        mv "$path" "$path.pre-dotfiles.$STAMP"
        echo "backup  $path -> $path.pre-dotfiles.$STAMP"
    fi
    ln -sfn "$target" "$path"
    echo "linked  $path -> $target"
}

# Links from the old layout, removed only if they still point into this repo.
# Both folders belong to Noctalia (export cache, downloaded catalog).
unlink_legacy() {
    local path="$1" target="$2"
    if [ -L "$path" ] && [ "$(readlink "$path")" = "$target" ]; then
        rm "$path"
        echo "removed $path (old layout)"
    fi
}

link "$REPO/config.toml"   "$CONFIG_DIR/config.toml"
link "$REPO/settings.toml" "$STATE_DIR/settings.toml"

unlink_legacy "$STATE_DIR/plugins/materialized/community/herdr"    "$REPO/plugins/herdr"
unlink_legacy "$STATE_DIR/plugins/materialized/community/displays" "$REPO/plugins/displays"
unlink_legacy "$STATE_DIR/community-templates/herdr"               "$REPO/templates/herdr"

# Without this marker a fresh install opens the first-run wizard, which would
# write its own choices over the restored settings.toml.
if [ ! -e "$STATE_DIR/.setup-complete" ]; then
    touch "$STATE_DIR/.setup-complete"
    echo "created $STATE_DIR/.setup-complete"
fi

if command -v noctalia >/dev/null 2>&1; then
    noctalia config validate
    if [ ! -d "$STATE_DIR/plugins/materialized" ]; then
        echo "note: on a fresh machine, 'unrecognized widget type' for official or" \
             "community plugins is expected until Noctalia's first start downloads them"
    fi
    # A running shell keeps the old settings in memory and would write them
    # back on its next save, so make it re-read the files now.
    if noctalia msg status >/dev/null 2>&1; then
        noctalia msg config-reload >/dev/null && echo "reloaded running shell"
    fi
else
    echo "noctalia is not installed; links are in place for when it is" >&2
fi
