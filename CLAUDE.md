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
  ai.sh             Agent CLI stubs, skill symlinks.
  finalize.sh       Start services, symlink the CLI onto PATH.
config/             Default configs, copied to ~/ at install.
themes/<slug>/      ghostty.conf, starship.toml, borders.sh, theme.json.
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

**A theme:** copy `themes/tokyo-night/`, change the hex values in all four
files, keep the filenames identical. Slug must match the directory name.

**An install step:** create `install/<name>.sh`, add the name to the `STEPS`
array in `install.sh`. Use `return`, never `exit`.

**A CLI subcommand:** add `cmd_<name>()` in `bin/omacos`, wire it into the
`case` in `main()`, and document it in `usage()` and the README.

## Things that will bite you

AeroSpace does not hot-reload — `aerospace reload-config` is required after any
`.aerospace.toml` change, and it's the only way to see TOML syntax errors.

Ghostty does not hot-reload either. New windows only.

`brew --prefix` differs between Apple Silicon (`/opt/homebrew`) and Intel
(`/usr/local`). Never hardcode either; use the `brew_prefix` helper.

`defaults write` changes often need a `killall Dock`/`Finder`, and a few need a
full logout. Say so in the output rather than leaving users confused.

Homebrew casks that install apps to `/Applications` may trigger Gatekeeper and
Accessibility prompts that no script can click through. Detect and instruct.
