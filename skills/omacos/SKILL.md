---
name: omacos
description: "Customize an omacos macOS environment — AeroSpace window manager keybindings and rules, Ghostty terminal settings, themes, Starship prompt, zsh configuration, and Homebrew packages. Use when the user asks to change their window manager keybinds, terminal appearance, shell aliases, system theme, or to install development tools on a Mac running omacos."
---

# omacos customization

Modify a user's omacos environment safely. omacos is a curated macOS setup:
AeroSpace for tiling, Ghostty for the terminal, Starship for the prompt,
JankyBorders for window highlighting, and zsh underneath.

## The one rule that matters

There are two directories and they are not interchangeable.

| Path | Status |
|---|---|
| `~/.local/share/omacos/` (or wherever the repo lives) | **READ-ONLY.** Git-managed. Wiped and replaced on every update. |
| `~/.config/` and `~/.aerospace.toml` | **The user's.** Edit these. |

Never write to the repo directory. Anything you put there is destroyed on the
next `omacos update`, and the user will lose work with no warning. If a change
seems to require editing the repo, that is a signal to stop and explain why,
not to proceed.

## Where things live

| What | Path | Reload |
|---|---|---|
| Window manager | `~/.aerospace.toml` | `aerospace reload-config` |
| Terminal | `~/.config/ghostty/config` | Restart Ghostty windows |
| Prompt | `~/.config/starship/starship.toml` | New shell |
| Shell (omacos layer) | `~/.config/omacos/omacos.zsh` | replaced on update — do not edit |
| Shell (user layer) | `~/.config/omacos/local.zsh` | `exec zsh` — **edit this one** |
| Window borders | `~/.config/borders/bordersrc` | `brew services restart borders` |
| Extra packages | `~/.config/omacos/Brewfile.local` | `brew bundle --file=...` |
| Active theme | `~/.config/omacos/current-theme` → symlink | `omacos theme set <name>` |

Shell aliases and functions go in `local.zsh`, never `omacos.zsh`.

## AeroSpace specifics

The modifier is `alt` (Option). Cmd belongs to macOS; binding it causes
collisions with system and app shortcuts. AeroSpace's event tap is global and
wins, so a `cmd-alt-i` binding removes DevTools from every browser.

Config is TOML. Bindings live under `[mode.main.binding]`, plus two submodes:
`[mode.extras.binding]` (entered with `alt-;`) and `[mode.service.binding]`
(`alt-shift-;`). Key names follow AeroSpace's own scheme: `alt-shift-h`,
`alt-enter`, `alt-slash`, `alt-minus`.
Reference: https://nikitabobko.github.io/AeroSpace/guide

A global `alt-<letter>` binding steals that character from every text field on
the machine. **Never bind `alt-e`, `alt-i`, `alt-n` or `alt-u`** — they are the
dead keys for ´ ˆ ˜ ¨, and omacos disables press-and-hold, so there would be no
way left to type an accented character. `alt-ctrl-<key>` costs nothing, because
holding Ctrl suppresses text input; prefer it for anything new.

`alt-h`, `alt-l`, `alt-slash`, `alt-space` and `alt-ctrl-v` are intentionally
unbound and are the right place to put a user's new binding.

Run `omacos keys` to see the current set — it is generated from the live
config, so it reflects any edit immediately.

Validate any change before declaring success:

```bash
aerospace reload-config    # errors print to stderr if the TOML is wrong
```

AeroSpace does **not** hot-reload. A config change does nothing until
`reload-config` runs. Ghostty does not hot-reload either — the user must open a
new window.

Per-app rules use `[[on-window-detected]]` blocks and need the app's bundle ID.
Get it with:

```bash
osascript -e 'id of app "Slack"'
```

Do not guess bundle IDs.

## Themes

A theme is a directory under `themes/<slug>/` whose `colors.toml` is the
source of truth; `ghostty.conf`, `starship.toml`, `borders.sh`, `macos.env` and
`theme.json` are generated from it by `tools/build-themes.sh`. Editing those
generated files by hand is always wrong — edit `colors.toml` and rebuild.

Creating a new theme means adding such a directory to the repo — which is the
one legitimate reason to touch the repo, and should be done as a git commit the
user can review, not as a silent edit.

Applying a theme also changes macOS itself: light/dark, accent colour, selection
highlight, the Finder folder icons, and the desktop wallpaper. If a user wants
their folder icons back, that is `omacos theme folders reset`, not a manual
xattr edit.

Applying a theme is always `omacos theme set <slug>`, never hand-editing the
symlink.

## Working style

Prefer `omacos` subcommands over manual file edits where one exists —
`omacos pkg foo` rather than `brew install foo`, because it records the package
so a fresh machine reproduces the setup.

Before editing any config, read the current file. Users customize heavily and
the defaults in the repo are frequently not what is actually on disk.

Make one change at a time and verify it. A broken `.aerospace.toml` leaves the
user with no window management until it is fixed, which is a bad thing to
discover after five unrelated edits.

State what you changed and how to undo it. `~/.aerospace.toml.omacos-backup-*`
files exist for this purpose.

## Recovery

If something is badly broken:

```bash
omacos doctor                      # what's missing or not running
omacos install --force-configs     # restore defaults, backing up current files
aerospace reload-config            # after any .aerospace.toml edit
```
