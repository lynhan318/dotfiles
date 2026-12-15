#!/usr/bin/env bash
# Keep workspace 1 first when the lid closes.
#
# With the lid shut niri switches the laptop panel (eDP-1) off and moves its
# workspace, "1: float", onto the Samsung -- appended after 2..5, so the bar's
# workspace pills read "2 3 4 5 1". This waits for that move to land, then puts
# the workspace back in front.
#
# Only the order on the Samsung changes: niri still remembers eDP-1 as the
# workspace's home, so opening the lid sends it back to the panel as before.
#
# Run from `switch-events { lid-close }` in config.kdl. niri may run the hook
# before it has moved the workspace, hence the wait. If no other screen is
# connected, the panel stays on, the workspace never moves, and this gives up
# after five seconds without doing anything.
set -euo pipefail

NAME="1: float"
PANEL="eDP-1"

for _ in $(seq 50); do
    output=$(niri msg -j workspaces | jq -r --arg n "$NAME" '.[] | select(.name == $n) | .output // empty')
    if [ -n "$output" ] && [ "$output" != "$PANEL" ]; then
        exec niri msg action move-workspace-to-index 1 --reference "$NAME"
    fi
    sleep 0.1
done
