#!/bin/bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
SOUNDS_DIR="$HOME/sounds/wc2"
SCRIPTS_DIR="$HOME/scripts"
SETTINGS_FILE="$HOME/.claude/settings.json"

HOOK_COMMAND="~/scripts/wc2_sound.sh"

echo "Installing Claude Code sound effects..."

# 1. Copy sounds
mkdir -p "$SOUNDS_DIR"
cp "$REPO_DIR/sounds/"*.wav "$SOUNDS_DIR/"
echo "  Copied sounds to $SOUNDS_DIR"

# 2. Copy script
mkdir -p "$SCRIPTS_DIR"
cp "$REPO_DIR/scripts/wc2_sound.sh" "$SCRIPTS_DIR/wc2_sound.sh"
chmod +x "$SCRIPTS_DIR/wc2_sound.sh"
echo "  Copied script to $SCRIPTS_DIR/wc2_sound.sh"

# 3. Merge Stop hook into settings.json
mkdir -p "$(dirname "$SETTINGS_FILE")"

merge_hook_jq() {
    local tmp
    tmp=$(mktemp)

    local input='{}'
    if [ -f "$SETTINGS_FILE" ]; then
        input=$(cat "$SETTINGS_FILE")
    fi

    echo "$input" | jq --arg cmd "$HOOK_COMMAND" '
        # Ensure .hooks.Stop exists as an array
        .hooks //= {} |
        .hooks.Stop //= [] |

        # Check if our hook entry already exists
        if (.hooks.Stop | map(select(.hooks[]?.command == $cmd)) | length > 0)
        then .
        else .hooks.Stop += [{"hooks": [{"type": "command", "command": $cmd}]}]
        end
    ' > "$tmp" && mv "$tmp" "$SETTINGS_FILE"
}

merge_hook_python() {
    python3 -c "
import json, os, sys

settings_file = '$SETTINGS_FILE'
hook_command = '$HOOK_COMMAND'

if os.path.exists(settings_file):
    with open(settings_file) as f:
        data = json.load(f)
else:
    data = {}

hooks = data.setdefault('hooks', {})
stop = hooks.setdefault('Stop', [])

# Check if our hook already exists
already_present = any(
    any(h.get('command') == hook_command for h in entry.get('hooks', []))
    for entry in stop
)

if not already_present:
    stop.append({'hooks': [{'type': 'command', 'command': hook_command}]})

with open(settings_file, 'w') as f:
    json.dump(data, f, indent=2)
    f.write('\n')
"
}

if command -v jq &>/dev/null; then
    merge_hook_jq
else
    merge_hook_python
fi
echo "  Updated $SETTINGS_FILE with Stop hook"

echo "Done! Claude Code will now play a sound when it finishes responding."
