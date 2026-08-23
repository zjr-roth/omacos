#!/usr/bin/env bash
# Place default configs. Never destroys user edits unless --force-configs.

install_config "config/aerospace/aerospace.toml" "$HOME/.aerospace.toml"
install_config "config/ghostty/config"           "$HOME/.config/ghostty/config"
install_config "config/starship/starship.toml"   "$HOME/.config/starship/starship.toml"
install_config "config/borders/bordersrc"        "$HOME/.config/borders/bordersrc"
chmod +x "$HOME/.config/borders/bordersrc" 2>/dev/null || true

# The omacos zsh layer is sourced from ~/.zshrc rather than replacing it,
# so whatever you already had keeps working.
mkdir -p "$HOME/.config/omacos"
cp "$OMACOS_ROOT/config/zsh/omacos.zsh" "$HOME/.config/omacos/omacos.zsh"
ok "Installed ~/.config/omacos/omacos.zsh"

# The AeroSpace config calls helper scripts for the bindings that need more
# than one command. TOML cannot ask where the repo lives, and the repo moves
# (Homebrew Cellar, ~/.local/share, a plain git checkout), so the config
# reaches them through a stable symlink instead of a hardcoded path.
link_path "$OMACOS_ROOT/libexec" "$HOME/.config/omacos/libexec"

zshrc="$HOME/.zshrc"
source_line='[[ -f ~/.config/omacos/omacos.zsh ]] && source ~/.config/omacos/omacos.zsh'
touch "$zshrc"
if ! grep -qF "omacos.zsh" "$zshrc"; then
  printf '\n# omacos\n%s\n' "$source_line" >> "$zshrc"
  ok "Hooked omacos.zsh into ~/.zshrc"
else
  info "$zshrc already sources omacos.zsh"
fi

# LazyVim, only if the user has no Neovim config yet.
if [[ ! -d "$HOME/.config/nvim" ]]; then
  info "Installing LazyVim starter..."
  git clone --depth 1 https://github.com/LazyVim/starter "$HOME/.config/nvim"
  rm -rf "$HOME/.config/nvim/.git"
  ok "LazyVim installed — run 'nvim' to let it bootstrap plugins"
else
  info "Existing ~/.config/nvim found — leaving your Neovim setup alone"
fi

# Teach Neovim to follow the active theme. This is a lazy.nvim plugin spec, so
# it only makes sense where there's a plugins directory to drop it into.
if [[ -d "$HOME/.config/nvim/lua/plugins" ]]; then
  install_config "config/nvim/omacos-theme.lua" "$HOME/.config/nvim/lua/plugins/omacos-theme.lua"
else
  info "No ~/.config/nvim/lua/plugins — skipping the Neovim theme hook"
fi

# Default theme, if none is set yet.
if [[ ! -L "$HOME/.config/omacos/current-theme" ]]; then
  "$OMACOS_ROOT/bin/omacos" theme set tokyo-night
fi
