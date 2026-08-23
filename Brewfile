# omacos Brewfile
# Edit ~/.config/omacos/Brewfile.local for personal additions — it is sourced
# after this file and never overwritten by updates.

tap "nikitabobko/tap"
tap "FelixKratz/formulae"

# ---- Window management -------------------------------------------------
cask "aerospace"                 # Tiling window manager (i3-like, no SIP changes)
brew "borders"                   # JankyBorders — active window highlighting

# ---- Terminal & shell --------------------------------------------------
cask "ghostty"
brew "starship"                  # Prompt
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"
brew "tmux"

# ---- CLI core ----------------------------------------------------------
brew "ripgrep"                   # rg  — fast grep
brew "fd"                        # fd  — fast find
brew "fzf"                       # fuzzy finder
brew "bat"                       # cat with syntax highlighting
brew "eza"                       # modern ls
brew "zoxide"                    # smarter cd
brew "jq"                        # JSON processor
brew "yq"                        # YAML processor
brew "btop"                      # system monitor
brew "tldr"                      # concise man pages
brew "wget"
brew "tree"

# ---- Git ---------------------------------------------------------------
brew "git"
brew "gh"                        # GitHub CLI
brew "lazygit"                   # Git TUI
brew "git-delta"                 # better diffs

brew "lazydocker"                # Docker TUI — target of the alt+shift+d binding

# ---- Editor ------------------------------------------------------------
brew "neovim"
brew "luarocks"                  # some LazyVim plugins want this

# ---- Languages & runtimes ---------------------------------------------
brew "mise"                      # runtime version manager (node, python, ruby)

# ---- AI ----------------------------------------------------------------
cask "claude-code"
brew "ollama"                    # local models, CLI
cask "lm-studio"                 # local models, GUI

# ---- Apps --------------------------------------------------------------
cask "raycast"                   # launcher — replaces Spotlight
cask "font-jetbrains-mono-nerd-font"
cask "obsidian"                  # notes — target of the alt+shift+o binding

# ---- Optional (uncomment as desired) ----------------------------------
# brew "sketchybar"              # status bar — powerful, fiddly
# cask "docker-desktop"
# cask "zed"
