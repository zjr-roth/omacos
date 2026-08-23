# omacos — working notes for Claude Code

## What this is

A Homebrew-installable macOS environment: AeroSpace tiling, Ghostty, Starship,
LazyVim, agent CLIs, and a theme system. Modeled on Omarchy, adapted to macOS.

Pure bash and config files. No build step, no compiled artifacts.

## Repo layout

```
install.sh          Orchestrator. Sources install/*.sh in order.
boot.sh             curl | bash entry point. Clones and calls install.sh.
Brewfile            Everything installed by default.
install/
  lib.sh            Shared helpers — logging, install_config, link_path.
  preflight.sh      macOS version, CLT, not-root checks.
  homebrew.sh       Install brew, add shellenv to ~/.zprofile.
  packages.sh       brew bundle + user's Brewfile.local.
  configs.sh        Place configs into ~/, hook zsh, install LazyVim.
  macos-defaults.sh System preference tweaks via `defaults write`.
  appearance.sh     Prime the Automation grant for light/dark switching.
  ai.sh             Agent CLI stubs, skill symlinks.
  finalize.sh       Start services, symlink the CLI onto PATH.
config/             Default configs, copied to ~/ at install.
  aerospace/aerospace.toml   -> ~/.aerospace.toml  (all keybindings)
themes/<slug>/      colors.toml (source) + generated per-tool configs.
libexec/            Helpers the configs call out to: JXA where bash cannot
                    reach a macOS API, bash for keybindings that need more
                    than one command. Symlinked to ~/.config/omacos/libexec
                    so .aerospace.toml can reach them by a stable path.
tools/              Maintainer scripts. Not shipped behaviour.
bin/omacos          User-facing CLI dispatcher.
skills/omacos/      Agent skill shipped to ~/.claude/skills etc.
Formula/omacos.rb   Homebrew formula (lives in the tap repo when published).
```

## Conventions

**Every script is idempotent.** Running `omacos install` five times must
produce the same result as running it once. Guard every mutation.

**Never destroy user data.** Use `install_config` and `link_path` from
`lib.sh`; both back up to `*.omacos-backup-<timestamp>` before overwriting, and
by default they refuse to overwrite at all unless `--force-configs` is set.

**Steps are sourced, not executed.** `install.sh` uses `source`, so step
scripts share `lib.sh` helpers and the exported `OMACOS_ROOT`. This means a
step script must not call `exit` — use `return`.

**Strict mode everywhere.** `set -euo pipefail` at the top of any standalone
script. Quote all variable expansions. Prefer `[[ ]]` over `[ ]`.

**Fail loudly on real problems, quietly on optional ones.** A missing Xcode CLT
is `die`. A package that failed to install is `warn` and continue.

**Option is a shared resource.** A global `alt-<key>` binding in AeroSpace
steals that character from every text field on the machine — `alt-8` is `•`,
`alt-;` is `…`. Never bind `alt-e`, `alt-i`, `alt-n`, `alt-u`: those are the
dead keys for ´ ˆ ˜ ¨, and `install/macos-defaults.sh` disables press-and-hold,
so binding them leaves no way at all to type an accented character. `alt-ctrl`
is the free plane — holding Ctrl suppresses text input, so it costs nothing.

**Never bind Cmd.** AeroSpace's event tap is global and wins, so one `cmd-alt-i`
binding removes DevTools from every browser on the system. Cmd belongs to macOS.

**Comment the why, not the what.** `# Kill window animations — they fight the
tiling manager` is useful. `# set the variable` is not.

## Testing

There is no CI harness. Before committing:

```bash
shellcheck install.sh install/*.sh bin/omacos boot.sh
bash -n install.sh                    # syntax check without running
./install.sh --only preflight         # run one step in isolation
```

Test destructive changes in a fresh macOS VM or a throwaway user account, not
on your daily machine.

## Adding things

**A package:** add to `Brewfile` with a trailing comment explaining what it is
and why it earns a place. The Brewfile is curated, not a dumping ground — every
addition costs install time for every user.

**A theme:** write `themes/<slug>/colors.toml` and run `./tools/build-themes.sh`.
That is the only supported route — `ghostty.conf`, `starship.toml`, `borders.sh`,
`macos.env` and `theme.json` are all generated from the palette, and hand-edits
to them are lost on the next build. The generator leaves `neovim.lua` and
`backgrounds/` alone, so a theme can ship its own colorscheme plugin and its own
wallpapers; without a `neovim.lua` it generates one driving `aether.nvim` from
the palette. Slug must match the directory name.

**A keybinding:** edit `config/aerospace/aerospace.toml` — never `~/.aerospace.toml`,
which belongs to the user and the installer. Check it against `omacos keys`,
which generates the cheatsheet by reading the installed config, so a new
binding needs no second edit anywhere. Anything longer than one simple command
goes in `libexec/omacos-<name>.sh` and is called through
`~/.config/omacos/libexec/`.

**An install step:** create `install/<name>.sh`, add the name to the `STEPS`
array in `install.sh`. Use `return`, never `exit`.

**A CLI subcommand:** add `cmd_<name>()` in `bin/omacos`, wire it into the
`case` in `main()`, and document it in `usage()` and the README.

## Things that will bite you

`exec-and-forget` runs under launchd's minimal PATH, not your shell's, so
`omacos` and Homebrew binaries are invisible to it unless `[exec.env-vars]` in
`.aerospace.toml` puts them back. That file is static and cannot call
`brew_prefix`, so it lists both prefixes.

AeroSpace does not hot-reload — `aerospace reload-config` is required after any
`.aerospace.toml` change, and it's the only way to see TOML syntax errors.

Ghostty does not hot-reload either. New windows only.

`brew --prefix` differs between Apple Silicon (`/opt/homebrew`) and Intel
(`/usr/local`). Never hardcode either; use the `brew_prefix` helper.

`defaults write` changes often need a `killall Dock`/`Finder`, and a few need a
full logout. Say so in the output rather than leaving users confused.

Homebrew casks that install apps to `/Applications` may trigger Gatekeeper and
Accessibility prompts that no script can click through. Detect and instruct.

**macOS ships bash 3.2** and that is the only bash on a fresh machine. No
associative arrays, no `${var^^}`, no `mapfile`. `${!indirect}` does work, and
is how `tools/build-themes.sh` carries a palette around.

Finder folder colours are not a setting. `AppleAccentColor` takes one of eight
preset integers and does not touch folder artwork at all, so themed folders mean
recolouring the icons and attaching them per folder. Always leave a way back —
`omacos theme folders reset`.

Wallpaper and folder icons go through `NSWorkspace`, which needs no permission.
Flipping light/dark immediately needs System Events, which needs an Automation
grant; `defaults write` alone waits for the next login. Do not reach for System
Events where an AppKit call exists.
