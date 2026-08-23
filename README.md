# omacos

An opinionated, keyboard-driven macOS development environment. One command, sane
defaults, tiling windows, and AI agents wired in from the start.

Inspired by [Omarchy](https://omarchy.org) — the same philosophy, adapted to
hardware you already own.

```bash
brew tap zjr-roth/omacos
brew install omacos
omacos install
```

**First-time setup notes:**

1. **Tap trust** — Homebrew will prompt you to trust third-party taps:
   ```bash
   brew trust nikitabobko/tap        # for AeroSpace
   brew trust felixkratz/formulae    # for JankyBorders
   ```
   This is a Homebrew security feature introduced in recent versions.

2. **Accessibility permission** — After installation, open AeroSpace from Applications and grant it Accessibility permission in System Settings > Privacy & Security > Accessibility. AeroSpace will not function without this.

## What you get

| Layer | Tool | Omarchy equivalent |
|---|---|---|
| Window manager | [AeroSpace](https://github.com/nikitabobko/AeroSpace) | Hyprland |
| Window borders | [JankyBorders](https://github.com/FelixKratz/JankyBorders) | Hyprland borders |
| Status bar | [SketchyBar](https://github.com/FelixKratz/SketchyBar) *(optional)* | Waybar |
| Terminal | Ghostty | Ghostty |
| Launcher | Raycast | Walker |
| Editor | Neovim + LazyVim | Neovim + LazyVim |
| Prompt | Starship | Starship |
| AI agents | Claude Code, Codex, Gemini, Copilot | same |
| Local models | Ollama, LM Studio | Ollama, LM Studio |

Plus the CLI layer that makes a terminal pleasant to live in: `ripgrep`, `fd`,
`fzf`, `bat`, `eza`, `zoxide`, `lazygit`, `btop`, `jq`, `gh`.

## Philosophy

**Opinionated, not restrictive.** Every default is a starting point you can
override. Nothing is hidden.

**Never clobber.** The installer backs up anything it would overwrite to
`~/.config/<tool>/<file>.omacos-backup-<timestamp>`.

**Two directories, one rule.**

- `~/.local/share/omacos/` — the repo. Git-managed. Wiped and replaced on every
  update. **Never edit anything here.**
- `~/.config/` — your configs. Yours forever. Edit freely.

**Idempotent.** Run `omacos install` as many times as you like.

## Keybindings

The binding set is a port of the [Omarchy hotkeys](https://omarchy.org/manual/hotkeys/).
The primary modifier is **Option (`alt`)**, standing in for Omarchy's Super.

| Omarchy | omacos |
| --- | --- |
| `Super` | `alt` |
| `Super + Shift` | `alt + shift` |
| `Super + Ctrl` | `alt + ctrl` |
| `Super + Alt` | extras mode — `alt + ;` |
| `Alt` (standalone) | `alt + \`` |
| anything with `Cmd` | never bound |

**Cmd is never bound.** AeroSpace installs a global event tap and swallows
whatever it grabs, so a single `cmd-alt-i` binding would remove DevTools from
every browser on the machine. `alt + ctrl` is used instead, and costs nothing:
holding Ctrl suppresses text input, so `ctrl-alt-<key>` consumes no Option
character.

`alt + k` prints all of this from your live config — see
[The cheatsheet](#the-cheatsheet).

### Navigating

| Key | Action |
|---|---|
| `alt + ←↓↑→` | Focus window in that direction |
| `alt + shift + ←↓↑→` | Move window in that direction |
| `alt + \`` / `alt + shift + \`` | Cycle windows in the workspace |
| `alt + ctrl + \`` / `+ shift` | Cycle monitors |
| `alt + w` | Close window |
| `alt + f` | Fullscreen |
| `alt + t` | Toggle tiling / floating |
| `alt + j` | Toggle split orientation |
| `alt + ,` | Accordion layout |
| `alt + -` / `alt + =` | Resize |
| `alt + ctrl + -` / `alt + ctrl + =` | Resize, bigger steps |
| `alt + s` | Summon the scratchpad workspace |
| `alt + ctrl + s` | Send window to the scratchpad |

### Workspaces

| Key | Action |
|---|---|
| `alt + 1..9` | Go to workspace |
| `alt + shift + 1..9` | Move window to workspace and follow |
| `alt + ctrl + 1..9` | Move window to workspace and stay |
| `alt + tab` / `alt + shift + tab` | Next / previous workspace |
| `alt + ctrl + tab` | Last workspace |
| `alt + ctrl + shift + ←↓↑→` | Move workspace to that monitor |

### Launching

| Key | Action |
|---|---|
| `alt + enter` | Terminal (Ghostty) |
| `alt + shift + enter` | Browser |
| `alt + ctrl + enter` | Claude Code |
| `alt + shift + space` | Raycast |
| `alt + shift + f` | Finder |
| `alt + shift + n` | Neovim |
| `alt + shift + d` | LazyDocker |
| `alt + shift + m` | Music |
| `alt + shift + c` | Calendar |
| `alt + shift + e` | Mail |
| `alt + shift + g` | Messages |
| `alt + shift + o` | Obsidian |
| `alt + shift + /` | Passwords |
| `alt + shift + a` | ChatGPT |
| `alt + shift + p` | Google Photos |
| `alt + shift + s` | Google Maps |
| `alt + shift + x` | X |
| `alt + shift + y` | YouTube |

Web-app bindings open the native Mac app when one is installed and a
chromeless Chrome window otherwise.

### System

| Key | Action |
|---|---|
| `alt + esc` | System menu — lock, sleep, restart, shut down, log out |
| `alt + ctrl + l` | Lock screen |
| `alt + ctrl + a/b/w/d/p` | Sound / Bluetooth / Wi-Fi / Displays / Battery settings |
| `alt + ctrl + t` | Activity (btop) |
| `alt + ctrl + q` | Calculator |
| `alt + ctrl + h` | System Information |
| `alt + ctrl + c` | Capture toolbar |
| `alt + ctrl + shift + c` | Colour picker |
| `alt + ctrl + i` | Toggle idle sleep (caffeinate) |
| `alt + shift + l` | Copy the frontmost browser's URL |
| `alt + ctrl + shift + a` | Pick an AI agent |

### Style

| Key | Action |
|---|---|
| `alt + ctrl + space` | Next wallpaper in the current theme |
| `alt + ctrl + shift + space` | Pick a theme |

### Extras mode (`alt + ;`)

Omarchy's `Super + Alt` plane. `esc` returns to main.

| Key | Action |
|---|---|
| `←↓↑→` | Directional resize |
| `-` / `=` | Resize in small steps |
| `enter` | Terminal with tmux |
| `b` | Browser, incognito |
| `a` | Grok |
| `g` | WhatsApp |
| `e` | New email |

### Service mode (`alt + shift + ;`)

AeroSpace's own plumbing. `esc` reloads the config and returns to main.

| Key | Action |
|---|---|
| `esc` | Reload config |
| `r` | Flatten the workspace tree |
| `f` | Toggle floating / tiling |
| `backspace` | Close all windows but current |
| `0` | Balance window sizes |
| `h/j/k/l` | Join window with its neighbour |
| `←↓↑→` | Move window to that monitor |
| `e` | Suspend tiling (`aerospace enable on` to undo) |

### The cheatsheet

```bash
omacos keys        # or alt + k
```

It is generated from your live `~/.aerospace.toml`, not from a copy kept in
this README, so it stays correct after you rebind things.

### What Option costs you

A global `alt-<key>` binding takes that character away from every text field on
the system. The port deliberately spends the cheap half of the namespace, but
these are gone:

| Chord | Character |
|---|---|
| `alt + -` | – en dash |
| `alt + ;` | … ellipsis |
| `alt + \`` | the grave dead key (à, è) |
| `alt + ,` | ≤ |
| `alt + 8` | • bullet |
| `alt + shift + 2` / `alt + shift + 8` | € / ° |

The accent dead keys — `alt + e` ´, `alt + i` ˆ, `alt + n` ˜, `alt + u` ¨ — are
deliberately left unbound, and **should stay that way**. `omacos install` turns
off press-and-hold for fast key repeat, so if those were bound there would be
no remaining way to type an accented character. The em dash (`alt + shift + -`)
is left free for the same reason.

`alt + h`, `alt + l`, `alt + /`, `alt + space` and `alt + ctrl + v` are unbound
and yours to take.

## Coming from Omarchy: what is not here

Around forty Omarchy bindings have no honest macOS equivalent. omacos does not
bind a key to something that looks right and does nothing. Here is every one,
and what to reach for instead.

### AeroSpace has no such feature

| Omarchy | Instead |
|---|---|
| `Super + G` and the whole grouping family | AeroSpace has no tabbed window groups. `alt + ,` (accordion) is the nearest stack. |
| `Super + L` dwindle / scrolling layout | Only tiles and accordion exist. |
| `Super + P` pseudo window style | No equivalent. |
| `Super + O` sticky floating | No always-on-top in AeroSpace or macOS. |
| `Super + Alt + F` full width | No full-width command. Use `alt + f` fullscreen. |
| `Super + Ctrl + F` fullscreen inside window | No nested fullscreen. |
| `Super + Home` save / restore window width | AeroSpace stores no per-window geometry. |
| `Super + Shift + Backspace` toggle gaps | Gaps are read at config load; there is no runtime command. |
| `Super + Backspace` window transparency | Ghostty's opacity is config-only and does not hot-reload. |
| `Super + Left/Right Mouse` drag, resize | AeroSpace binds keyboard events only. |
| `Super + Scroll` workspace scrolling | Same. |

### macOS already does it

| Omarchy | Instead |
|---|---|
| `Super + C / X / V` universal clipboard | `cmd + c/x/v` — already universal, including in Ghostty. |
| `Ctrl + Alt + Del` close all windows | `cmd + alt + esc` (Force Quit), or service mode `backspace`. |
| `Super + Ctrl + E` emoji picker | `ctrl + cmd + space`. |
| `Super + Ctrl + Z` screen zoom | System Settings → Accessibility → Zoom (`ctrl` + scroll). |
| `Print Screen` and friends | `cmd + shift + 3/4/5`. Mac keyboards have no PrintScreen key. |
| `Super + Ctrl + X`, `F9` dictation | Press `Fn` twice. |
| `Super + Ctrl + S` share | AirDrop. |
| `Super + Ctrl + Alt + D` calendar panel | Notification Centre. |
| `Alt + Volume/Brightness` fine steps | `shift + option` + the volume or brightness key gives quarter steps. |
| `Alt + Play` next / previous track | The dedicated `⏭` / `⏮` keys. |
| Keyboard backlight bindings | `F5` / `F6`. |
| `Super + Shift + Alt + X` XCompose | System Settings → Keyboard → Text Replacements. |

### macOS exposes no API

| Omarchy | Note |
|---|---|
| All five notification bindings | Nothing can enumerate, dismiss or replay delivered notifications from outside the app that posted them. |
| `Super + Ctrl + ,` silence notifications | Focus modes are reachable only through a user-authored Shortcut. |
| `Super + Ctrl + N` nightlight | Night Shift has no supported CLI. |
| `Super + Ctrl + Delete` display on/off, mirroring | No supported API. |
| `Super + /` monitor scaling | No CLI for display scaling. System Settings → Displays. |
| `Super + Ctrl + Print Screen` OCR | Live Text works, but only interactively on an image. |
| `Shift + Play` next media source | No API. |
| `Super + Ctrl + R` reminders, `Super + Ctrl + Alt + T/B/W` notices | Omarchy-specific daemons. The menu bar already shows time, battery and weather. |

### Needs setup we cannot do for you

| Omarchy | Instead |
|---|---|
| `Super + Space` Omarchy menu | Set Option+Space as Raycast's hotkey in Raycast Settings. Deliberately not bound here — if AeroSpace grabbed it, Raycast would never see the key. |
| `Super + Ctrl + V` clipboard manager | Raycast Settings → Extensions → Clipboard History. omacos does not guess at Raycast deeplinks. |

### Dropped as not worth a dependency

| Omarchy | Note |
|---|---|
| `Super + Ctrl + .` transcode media | Would need `ffmpeg` plus a TUI to drive it. |
| `Alt + Shift + D` download page video | Would need `yt-dlp`. |
| `Shift + Mute` next audio output | Would need `switchaudio-osx`. Option-click the volume icon in Control Centre. |
| `Super + Shift + Alt + F` file manager in terminal's cwd | AeroSpace cannot read the focused terminal's working directory. |
| `Super + Shift + W` Omawrite, `Super + Shift + Alt + M` cliamp, `Super + Ctrl + Return` Herdr | No macOS equivalents. `alt + ctrl + enter` opens Claude Code in place of Herdr. |
| `CapsLock` emoji and completion leaders | Would need Karabiner-Elements. The completions half is free via System Settings → Keyboard → Text Replacements. |

### Permissions these bindings need

| What | Permission | Symptom if missing |
|---|---|---|
| Every binding | **Accessibility** for AeroSpace | Nothing tiles at all |
| `alt + esc` restart / shut down / log out | **Automation → System Events** | Menu appears, choice does nothing |
| `alt + shift + l` copy URL | **Automation → your browser** | Notification saying no URL came back |
| `alt + ctrl + l` lock | Lock Screen → *Require password* | Display sleeps but does not lock |
| Theme light/dark switching | **Automation → System Events** | Appearance waits for next login |

macOS raises each prompt the first time the binding runs. `omacos install` asks
for the System Events grant up front so it is not a surprise later.

## The `omacos` command

```
omacos install            # Full bootstrap (idempotent)
omacos update             # Pull latest, re-run install
omacos theme list         # Show available themes
omacos theme set <name>   # Apply a theme everywhere
omacos theme next         # Cycle to the next theme
omacos theme pick         # Choose a theme from a native picker
omacos theme wallpaper    # Cycle wallpapers within the current theme
omacos theme folders reset  # Restore the stock Finder folder icons
omacos pkg <formula>      # Install a package and record it
omacos keys               # Print the keybinding cheatsheet
omacos doctor             # Diagnose a broken setup
omacos config <tool>      # Open a config file in $EDITOR
```

## Themes

22 themes ported from [Omarchy](https://omarchy.org/manual/themes/). One command
re-dresses the whole machine:

| Surface | What changes |
| --- | --- |
| Ghostty | Background, foreground, cursor, 16-color palette |
| Starship | Prompt colors, via a `[palettes.omacos]` table |
| borders | Active/inactive window border colors |
| Neovim | Colorscheme — the theme's own plugin, or `aether.nvim` fed its palette |
| macOS | Light/dark, accent color, selection highlight |
| Finder | Folder icons retinted to the accent |
| Desktop | Wallpaper, from the theme's own backgrounds |

```
themes/tokyo-night/
├── colors.toml      Source of truth — the whole palette
├── ghostty.conf     generated
├── starship.toml    generated
├── borders.sh       generated
├── macos.env        generated — appearance, accent, folder tint
├── theme.json       generated — name, mode, accent
├── neovim.lua       the theme's colorscheme spec
└── backgrounds/     wallpapers, cycled by `omacos theme wallpaper`
```

| Theme | Mode | Theme | Mode |
| --- | --- | --- | --- |
| `catppuccin` | dark | `matte-black` | dark |
| `catppuccin-latte` | light | `miasma` | dark |
| `ethereal` | dark | `nord` | dark |
| `everforest` | dark | `osaka-jade` | dark |
| `flexoki-light` | light | `retro-82` | dark |
| `gruvbox` | dark | `ristretto` | dark |
| `hackerman` | dark | `rose-pine` | light |
| `kanagawa` | dark | `solitude` | dark |
| `last-horizon` | dark | `tokyo-night` | dark |
| `lumon` | dark | `vantablack` | dark |
| `lupine` | light | `white` | light |

### What macOS will and will not do

Finder has no themed-folder setting, so omacos recolors the system folder icons
itself and attaches them as ordinary custom icons. Reversible with
`omacos theme folders reset`, or per folder via Get Info.

The accent color snaps to the nearest of Apple's eight presets — that is the
only thing `AppleAccentColor` accepts. The theme's exact color still lands on
the selection highlight, which does take arbitrary RGB.

Ghostty and Neovim do not hot-reload. New windows only.

### Adding a theme

Write `themes/<slug>/colors.toml`, then:

```bash
./tools/build-themes.sh
```

That regenerates every derived file from the palette. It never overwrites
`neovim.lua` or `backgrounds/`, so a theme can ship its own colorscheme plugin
and its own wallpapers. Pull requests welcome.

## AI

Agent CLIs are installed but not authenticated — run each once and log in.

```bash
claude          # Claude Code
codex           # OpenAI Codex
gemini          # Google Gemini
copilot         # GitHub Copilot
```

Local models via `ollama` (CLI) or LM Studio (GUI). Apple Silicon's unified
memory makes this genuinely practical — a 30B model runs comfortably on 32GB.

There's an omacos agent skill at `skills/omacos/SKILL.md`, symlinked into
`~/.claude/skills/`, `~/.codex/skills/`, and `~/.agents/skills/`. It teaches
agents the two-directory rule above so they edit `~/.config/` instead of
stomping the git-managed repo.

**Treat it as experimental.** Run in plan mode first, and know that
`omacos install --force-configs` restores defaults if an agent makes a mess.

## Requirements

- macOS 13 (Ventura) or later
- Apple Silicon or Intel
- Xcode Command Line Tools (the installer prompts if missing)

## Troubleshooting

### borders fails to install

JankyBorders requires up-to-date Command Line Tools. If you see an error like "Your Command Line Tools are too outdated", update them:

```bash
sudo rm -rf /Library/Developer/CommandLineTools
sudo xcode-select --install
```

Then re-run `omacos install`. Window borders are optional — AeroSpace works fine without them.

### Accessibility permission not granted

AeroSpace requires Accessibility permission to manage windows. If windows aren't tiling:

1. Open **System Settings > Privacy & Security > Accessibility**
2. Ensure **AeroSpace** is listed and enabled
3. If not listed, try triggering a window action (e.g., `alt+enter`) to prompt macOS

## Uninstall

```bash
omacos uninstall     # Removes symlinks and launch agents, keeps your configs
brew uninstall omacos
```

## License

MIT
