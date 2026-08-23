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

The modifier is **Option (`alt`)**, not Command — macOS has already claimed most
of Cmd, and fighting it produces misery.

### Windows

| Key | Action |
|---|---|
| `alt + enter` | New terminal |
| `alt + b` | Browser |
| `alt + f` | Finder |
| `alt + q` | Close window |
| `alt + h/j/k/l` | Focus left/down/up/right |
| `alt + shift + h/j/k/l` | Move window |
| `alt + -` / `alt + =` | Resize |
| `alt + /` | Toggle tiles horizontal/vertical |
| `alt + ,` | Accordion layout |
| `alt + shift + space` | Toggle floating |
| `alt + shift + f` | Fullscreen |

### Workspaces

| Key | Action |
|---|---|
| `alt + 1..9` | Go to workspace |
| `alt + shift + 1..9` | Move window to workspace |
| `alt + tab` | Last workspace |
| `alt + shift + tab` | Move workspace to next monitor |

### Service mode (`alt + shift + ;`)

| Key | Action |
|---|---|
| `esc` | Reload config |
| `r` | Reset layout |
| `backspace` | Close all windows but current |
| `f` | Toggle floating/tiling |

## The `omacos` command

```
omacos install            # Full bootstrap (idempotent)
omacos update             # Pull latest, re-run install
omacos theme list         # Show available themes
omacos theme set <name>   # Apply a theme everywhere
omacos theme next         # Cycle to the next theme
omacos theme wallpaper    # Cycle wallpapers within the current theme
omacos theme folders reset  # Restore the stock Finder folder icons
omacos pkg <formula>      # Install a package and record it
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
