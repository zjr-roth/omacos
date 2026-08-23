# omacos — zsh layer
#
# Sourced from ~/.zshrc. This file is replaced on update; put personal
# customizations in ~/.config/omacos/local.zsh instead (sourced at the end).

# ---------------------------------------------------------------------------
# PATH
# ---------------------------------------------------------------------------
export PATH="$HOME/.local/bin:$PATH"

# Ghostty CLI — cask installs the app but not the CLI binary
[[ -d "/Applications/Ghostty.app" ]] && \
  export PATH="/Applications/Ghostty.app/Contents/MacOS:$PATH"

# ---------------------------------------------------------------------------
# History — large, shared, deduplicated
# ---------------------------------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS INC_APPEND_HISTORY EXTENDED_HISTORY

# ---------------------------------------------------------------------------
# Navigation
# ---------------------------------------------------------------------------
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS
setopt INTERACTIVE_COMMENTS

# ---------------------------------------------------------------------------
# Completion
# ---------------------------------------------------------------------------
autoload -Uz compinit
compinit -C
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu select

# ---------------------------------------------------------------------------
# Editor
# ---------------------------------------------------------------------------
export EDITOR="nvim"
export VISUAL="nvim"

# ---------------------------------------------------------------------------
# Aliases — modern replacements
# ---------------------------------------------------------------------------
if command -v eza >/dev/null; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -l --icons --group-directories-first --git'
  alias la='eza -la --icons --group-directories-first --git'
  alias lt='eza --tree --level=2 --icons'
fi

command -v bat >/dev/null && alias cat='bat --paging=never'
command -v btop >/dev/null && alias top='btop'
command -v nvim >/dev/null && { alias vim='nvim'; alias vi='nvim'; }
command -v lazygit >/dev/null && alias lg='lazygit'

alias g='git'
alias gs='git status --short --branch'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --decorate -20'
alias gd='git diff'

alias ..='cd ..'
alias ...='cd ../..'
alias mkdir='mkdir -p'

# omacos itself
alias omc='omacos'
alias omcu='omacos update'

# AI agents — 'cx' matches Omarchy's shorthand
alias cx='claude'

# ---------------------------------------------------------------------------
# Tool initialization
# ---------------------------------------------------------------------------
command -v starship >/dev/null && eval "$(starship init zsh)"
command -v zoxide   >/dev/null && eval "$(zoxide init zsh --cmd cd)"
command -v mise     >/dev/null && eval "$(mise activate zsh)"

# fzf
if command -v fzf >/dev/null; then
  source <(fzf --zsh) 2>/dev/null || true
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border --info=inline'
fi

# zsh plugins from Homebrew
_brew_prefix="$(brew --prefix 2>/dev/null)"
if [[ -n "$_brew_prefix" ]]; then
  [[ -f "$_brew_prefix/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && \
    source "$_brew_prefix/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
  # Syntax highlighting must be sourced last.
  [[ -f "$_brew_prefix/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] && \
    source "$_brew_prefix/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
unset _brew_prefix

# ---------------------------------------------------------------------------
# Functions
# ---------------------------------------------------------------------------

# mkcd — make a directory and enter it
mkcd() { mkdir -p "$1" && cd "$1"; }

# ff — fuzzy-find a file and open it in $EDITOR
ff() {
  local file
  file=$(fzf --preview 'bat --style=numbers --color=always {} 2>/dev/null || cat {}')
  [[ -n "$file" ]] && "$EDITOR" "$file"
}

# fkill — fuzzy-select a process and kill it
fkill() {
  local pid
  pid=$(ps -ef | sed 1d | fzf -m | awk '{print $2}')
  [[ -n "$pid" ]] && echo "$pid" | xargs kill -"${1:-9}"
}

# extract — one command for every archive format
extract() {
  [[ -f "$1" ]] || { echo "No such file: $1"; return 1; }
  case "$1" in
    *.tar.bz2) tar xjf "$1"   ;;
    *.tar.gz)  tar xzf "$1"   ;;
    *.tar.xz)  tar xJf "$1"   ;;
    *.tar)     tar xf "$1"    ;;
    *.bz2)     bunzip2 "$1"   ;;
    *.gz)      gunzip "$1"    ;;
    *.zip)     unzip "$1"     ;;
    *.7z)      7z x "$1"      ;;
    *)         echo "Don't know how to extract $1" ;;
  esac
}

# ---------------------------------------------------------------------------
# Personal overrides — never touched by omacos updates
# ---------------------------------------------------------------------------
[[ -f "$HOME/.config/omacos/local.zsh" ]] && source "$HOME/.config/omacos/local.zsh"
