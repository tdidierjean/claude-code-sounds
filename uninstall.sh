#!/bin/bash
set -euo pipefail

SOUNDS_DIR="$HOME/sounds/wc2"
SCRIPTS_DIR="$HOME/scripts"
SETTINGS_FILE="$HOME/.claude/settings.json"

HOOK_COMMAND="~/scripts/wc2_sound.sh"

echo "Uninstalling Claude Code sound effects..."

# 1. Remove sounds
if [ -d "$SOUNDS_DIR" ]; then
    rm -rf "$SOUNDS_DIR"
    echo "  Removed $SOUNDS_DIR"
    # Remove ~/sounds/ if empty
    rmdir "$HOME/sounds" 2>/dev/null && echo "  Removed empty $HOME/sounds/" || true
else
    echo "  $SOUNDS_DIR not found, skipping"
fi

# 2. Remove script
if [ -f "$SCRIPTS_DIR/wc2_sound.sh" ]; then
    rm "$SCRIPTS_DIR/wc2_sound.sh"
    echo "  Removed $SCRIPTS_DIR/wc2_sound.sh"
    # Remove ~/scripts/ if empty
    rmdir "$SCRIPTS_DIR" 2>/dev/null && echo "  Removed empty $SCRIPTS_DIR/" || true
else
    echo "  $SCRIPTS_DIR/wc2_sound.sh not found, skipping"
fi

# 3. Remove our hook entry from settings.json
if [ -f "$SETTINGS_FILE" ]; then
    remove_hook_jq() {
        local tmp
        tmp=$(mktemp)

        jq --arg cmd "$HOOK_COMMAND" '
            if .hooks?.Stop? then
                .hooks.Stop = [.hooks.Stop[] | select(.hooks | map(select(.command == $cmd)) | length == 0)] |
                if (.hooks.Stop | length) == 0 then del(.hooks.Stop) else . end |
                if (.hooks | length) == 0 then del(.hooks) else . end
            else .
            end
        ' "$SETTINGS_FILE" > "$tmp" && mv "$tmp" "$SETTINGS_FILE"
    }

    remove_hook_python() {
        python3 -c "
import json, os

settings_file = '$SETTINGS_FILE'
hook_command = '$HOOK_COMMAND'

with open(settings_file) as f:
    data = json.load(f)

hooks = data.get('hooks', {})
stop = hooks.get('Stop', [])

# Remove entries containing our hook command
stop = [
    entry for entry in stop
    if not any(h.get('command') == hook_command for h in entry.get('hooks', []))
]

if stop:
    hooks['Stop'] = stop
elif 'Stop' in hooks:
    del hooks['Stop']

if hooks:
    data['hooks'] = hooks
elif 'hooks' in data:
    del data['hooks']

with open(settings_file, 'w') as f:
    json.dump(data, f, indent=2)
    f.write('\n')
"
    }

    if command -v jq &>/dev/null; then
        remove_hook_jq
    else
        remove_hook_python
    fi
    echo "  Removed Stop hook from $SETTINGS_FILE"
else
    echo "  $SETTINGS_FILE not found, skipping"
fi

echo "Done! Sound effects have been removed."
