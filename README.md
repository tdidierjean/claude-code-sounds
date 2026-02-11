# Claude Code Sound Effects

Plays a random sound effect when Claude Code finishes responding, using the [Stop hook](https://docs.anthropic.com/en/docs/claude-code/hooks). Ships with Warcraft 2 Peasant sounds as a fun default, but you can swap in any `.wav` files you like.

## Requirements

- macOS (uses `afplay`)
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code)

## Install

```bash
git clone https://github.com/YOUR_USERNAME/claude-code-sounds.git
cd claude-code-sounds
./install.sh
```

This copies the sounds and script to `~/sounds/wc2/` and `~/scripts/`, and adds a Stop hook to `~/.claude/settings.json`. Safe to run multiple times.

## Uninstall

```bash
./uninstall.sh
```

Removes the sounds, script, and hook entry. Leaves `settings.json` and any other settings intact.

## Customization

Want different sounds? Replace the `.wav` files in the `sounds/` directory with your own, then re-run `./install.sh`. Any `.wav` file will work — the script picks one at random each time.

## How it works

Claude Code's [hooks system](https://docs.anthropic.com/en/docs/claude-code/hooks) lets you run shell commands on specific events. The install script registers a **Stop hook** that fires after every assistant response. The hook runs `wc2_sound.sh`, which picks a random `.wav` from `~/sounds/wc2/` and plays it in the background with `afplay`.

## Included sounds

Warcraft 2 Peasant/Peon voice lines, sourced from [thanatosrealms.com](https://www.thanatosrealms.com):

| File | Sound |
|------|-------|
| `acknowledge1.wav` | "Yes?" |
| `acknowledge2.wav` | "Hm?" |
| `acknowledge3.wav` | "What?" |
| `acknowledge4.wav` | "Yes, me lord?" |
| `ready.wav` | "Ready to work!" |
| `work-complete.wav` | "Work complete." |
