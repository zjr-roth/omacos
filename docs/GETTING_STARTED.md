# Getting started

Everything needed to take this scaffold from a folder to a working, installable
project.

---

## 1. Put it on disk and into git

```bash
mkdir -p ~/code && cd ~/code
# move the unzipped omacos/ folder here, then:
cd omacos
git init
git add .
git commit -m "Initial omacos scaffold"
```

Create the GitHub repo and push:

```bash
gh repo create omacos --public --source=. --remote=origin --push
```

Replace `YOURNAME` throughout the repo with your GitHub username:

```bash
grep -rl YOURNAME . | xargs sed -i '' 's/YOURNAME/your-github-username/g'
git commit -am "Set repo owner"
```

---

## 2. Set up the Claude Project

A Project keeps this work in one place with persistent context, so you don't
re-explain the architecture every session.

**Create it:** in the Claude app, go to Projects → New Project. Name it
`omacos`.

**Add project instructions.** Paste this into the project's custom instructions
field:

> I'm building omacos, an opinionated macOS development environment installable
> via Homebrew — a macOS equivalent of Omarchy. It's pure bash: an idempotent
> installer, curated Brewfile, AeroSpace tiling window manager config, Ghostty
> and Starship configs, a theme system, and a CLI dispatcher.
>
> I'm a self-taught programmer with JavaScript/TypeScript and Python experience;
> bash and macOS internals are newer to me, so explain shell idioms and macOS
> specifics when they're non-obvious rather than assuming.
>
> Principles for this project: every script must be idempotent; never destroy
> user configs without a timestamped backup; the repo directory is read-only to
> users and `~/.config` is theirs; fail loudly on real problems and quietly on
> optional ones; comment the why, not the what.
>
> When suggesting shell code, use `set -euo pipefail`, quote expansions, and
> prefer `[[ ]]`. Point out where Apple Silicon and Intel differ. Flag anything
> that needs Accessibility permissions or a logout to take effect.

**Add to project knowledge:** upload `CLAUDE.md`, `README.md`, and
`skills/omacos/SKILL.md`. That gives every conversation the layout and
conventions without you pasting them.

**Use Claude Code in the repo itself** for actual edits. From `~/code/omacos`,
run `claude`. It reads `CLAUDE.md` automatically and works against real files.
Install it with `brew install --cask claude-code` (or
`curl -fsSL https://claude.ai/install.sh | bash`); the Homebrew cask is already
in this project's Brewfile. Docs: https://docs.claude.com/en/docs/claude-code/overview

Rough division of labor: the Project for design conversations, research, and
"how should this work"; Claude Code for writing and testing the code.

---

## 3. Test it locally before publishing

The installer changes your actual system, so go stepwise.

```bash
# Syntax check everything
bash -n install.sh
brew install shellcheck
shellcheck install.sh install/*.sh bin/omacos boot.sh

# Run one step at a time
./install.sh --only preflight
./install.sh --only homebrew
./install.sh --only packages     # the slow one
./install.sh --only configs
./install.sh --only ai

# Skip the system tweaks until you've read them
./install.sh --skip-defaults
```

Then open AeroSpace from Applications and grant Accessibility permission —
nothing works until you do.

```bash
omacos doctor
```

**Safer still:** make a test user account (System Settings → Users & Groups),
log in as them, and run the full installer there. Nothing touches your real
setup, and you find out what a genuinely fresh install does.

---

## 4. Publish the Homebrew tap

Homebrew requires the tap repo be named `homebrew-<tapname>`.

```bash
# Tag a release in the main repo
git tag v0.1.0 && git push --tags

# Get the tarball hash
curl -sL https://github.com/YOURNAME/omacos/archive/refs/tags/v0.1.0.tar.gz \
  | shasum -a 256
```

Create a second repo named `homebrew-omacos`, put `Formula/omacos.rb` in it
with that sha256 filled in, and push. Then anyone can run:

```bash
brew tap YOURNAME/omacos
brew install omacos
omacos install
```

Verify before announcing:

```bash
brew install --build-from-source YOURNAME/omacos/omacos
brew test omacos
brew audit --strict --online YOURNAME/omacos/omacos
```

---

## 5. Suggested build order

The scaffold runs, but it's a skeleton. Roughly in order of value:

1. **Live on it for a week.** Use the AeroSpace binds daily and fix what annoys
   you. Every good default in Omarchy came from this, not from planning.
2. **Tune the Brewfile** to what you actually reach for.
3. **Add SketchyBar** — a status bar with workspace indicators. The fiddliest
   piece, and the one that makes it feel like a coherent environment rather
   than a pile of tools.
4. **Expand the theme system.** Themes are the most visible payoff and the
   easiest contribution for anyone else who finds the repo.
5. **Add `omacos backup` / `restore`** — snapshot `~/.config` into a git repo
   so a new machine is one command.
6. **Write a proper test harness.** A shell script that runs the installer in a
   throwaway user account and asserts the expected files exist.

---

## 6. Known gaps in the scaffold

These are deliberate — placeholders you'll want to fill:

- `Formula/omacos.rb` has a dummy sha256 and `YOURNAME` placeholders.
- SketchyBar is commented out in the Brewfile; there's no bar config yet.
- The lazy agent stubs assume `npx` (via `mise` + node); if node isn't
  installed the first invocation fails with an unhelpful message. Worth adding
  a check.
- No uninstall for `macos-defaults.sh`. Writing the inverse `defaults write`
  commands is a genuinely useful addition.
- `theme_next` uses `ls` output, which breaks on directory names with spaces.
  Fine for now since slugs are hyphenated, but fragile.
