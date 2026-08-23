#!/usr/bin/env bash
# Regenerate the derived files in themes/<slug>/ from that theme's colors.toml.
#
# colors.toml is the source of truth for a theme. Everything else is generated
# from it and should not be hand-edited — except neovim.lua and backgrounds/,
# which a theme may ship itself and which this script never overwrites.
#
# There is no build step at install time. This runs on a maintainer's machine
# and the output is committed, so a user's install stays a plain file copy.
#
# The palette schema and the Ghostty/Neovim colour mappings follow Omarchy
# (MIT, Copyright David Heinemeier Hansson) so themes stay interchangeable.
#
# bash 3.2 compatible — that is what ships with macOS, and omacos runs before
# a newer bash is necessarily installed.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# ------------------------------------------------------------------- palette

# Colours live in C_<key> globals. bash 3.2 has no associative arrays, but it
# does have ${!indirect}, which is enough.
c()     { local n="C_$1"; printf '%s' "${!n:-}"; }
set_c() { eval "C_$1=\"\$2\""; }

reset_colors() {
  local v
  for v in $(compgen -v C_ 2>/dev/null || true); do unset "$v"; done
}

load_colors() {
  local file="$1" line key value
  reset_colors
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ $line =~ ^[[:space:]]*([a-z_]+)[[:space:]]*=[[:space:]]*\"([^\"]*)\" ]] || continue
    key="${BASH_REMATCH[1]}"
    value="${BASH_REMATCH[2]}"
    set_c "$key" "$value"
  done < "$file"

  # The same fallbacks Omarchy resolves, so a theme that omits an optional key
  # still renders every template.
  [[ -n "$(c selection_background)" ]] || set_c selection_background "$(c selection)"
  [[ -n "$(c selection_background)" ]] || set_c selection_background "$(c background)"
  [[ -n "$(c selection_foreground)" ]] || set_c selection_foreground "$(c bright_foreground)"
  [[ -n "$(c orange)" ]] || set_c orange "$(c yellow)"
  [[ -n "$(c brown)"  ]] || set_c brown  "$(c red)"
}

# ---------------------------------------------------------------- colour math

r_of() { printf '%d' "0x${1:1:2}"; }
g_of() { printf '%d' "0x${1:3:2}"; }
b_of() { printf '%d' "0x${1:5:2}"; }

# mix <hex-a> <hex-b> <percent-toward-b>
mix() {
  local a="$1" b="$2" p="$3" r g bl
  r=$((  ( $(r_of "$a") * (100 - p) + $(r_of "$b") * p ) / 100 ))
  g=$((  ( $(g_of "$a") * (100 - p) + $(g_of "$b") * p ) / 100 ))
  bl=$(( ( $(b_of "$a") * (100 - p) + $(b_of "$b") * p ) / 100 ))
  printf '#%02x%02x%02x' "$r" "$g" "$bl"
}

# Perceived brightness, 0-255. Integer math on purpose — good enough to decide
# "can you read this against the background", and keeps the script dep-free.
lum() { echo $(( ( $(r_of "$1") * 299 + $(g_of "$1") * 587 + $(b_of "$1") * 114 ) / 1000 )); }

# readable <hex> [min-separation] — nudge a colour toward the foreground until
# it stands off the background. Some themes pick accents that all but vanish on
# their own background; a prompt you cannot read is worse than an off-brand one.
readable() {
  local co="$1" want="${2:-60}" bg fg d i=0
  bg="$(c background)"; fg="$(c bright_foreground)"
  while [ "$i" -lt 8 ]; do
    d=$(( $(lum "$co") - $(lum "$bg") ))
    [ "$d" -lt 0 ] && d=$(( -d ))
    [ "$d" -ge "$want" ] && break
    co="$(mix "$co" "$fg" 25)"
    i=$((i + 1))
  done
  printf '%s' "$co"
}

# HSV hue in degrees, or -1 for a pure grey.
hue_of() {
  local r g b mx mn d hue
  r="$(r_of "$1")"; g="$(g_of "$1")"; b="$(b_of "$1")"
  mx=$r; [ "$g" -gt "$mx" ] && mx=$g; [ "$b" -gt "$mx" ] && mx=$b
  mn=$r; [ "$g" -lt "$mn" ] && mn=$g; [ "$b" -lt "$mn" ] && mn=$b
  d=$(( mx - mn ))
  [ "$d" -eq 0 ] && { echo -1; return; }
  if   [ "$mx" -eq "$r" ]; then hue=$(( 60 * (g - b) / d ))
  elif [ "$mx" -eq "$g" ]; then hue=$(( 60 * (b - r) / d + 120 ))
  else                          hue=$(( 60 * (r - g) / d + 240 ))
  fi
  [ "$hue" -lt 0 ] && hue=$(( hue + 360 ))
  echo $(( hue % 360 ))
}

# HSV saturation, 0-100.
sat_of() {
  local r g b mx mn
  r="$(r_of "$1")"; g="$(g_of "$1")"; b="$(b_of "$1")"
  mx=$r; [ "$g" -gt "$mx" ] && mx=$g; [ "$b" -gt "$mx" ] && mx=$b
  mn=$r; [ "$g" -lt "$mn" ] && mn=$g; [ "$b" -lt "$mn" ] && mn=$b
  [ "$mx" -eq 0 ] && { echo 0; return; }
  echo $(( (mx - mn) * 100 / mx ))
}

# macOS only accepts one of eight preset accent colours, so snap the theme's
# accent to the closest one. Match on hue, not RGB distance: Apple's presets are
# fully saturated, so raw distance drags every pastel accent to graphite —
# Tokyo Night's blue included.
APPLE_ACCENT_HUES="0:358 1:26 2:47 3:105 4:211 5:299 6:328"

nearest_apple_accent() {
  local target="$1" hue sat best="" best_d=-1 entry id h d
  sat="$(sat_of "$target")"
  hue="$(hue_of "$target")"
  # Greys and near-greys have no meaningful hue — that is what Graphite is for.
  if [ "$hue" -lt 0 ] || [ "$sat" -lt 18 ]; then printf '%s' "-1"; return; fi

  for entry in $APPLE_ACCENT_HUES; do
    id="${entry%%:*}"; h="${entry##*:}"
    d=$(( hue - h ))
    [ "$d" -lt 0 ] && d=$(( -d ))
    [ "$d" -gt 180 ] && d=$(( 360 - d ))
    if [ "$best_d" -lt 0 ] || [ "$d" -lt "$best_d" ]; then best_d=$d; best=$id; fi
  done
  printf '%s' "$best"
}

# AppleHighlightColor wants floats: "0.470588 0.509804 0.294118 Name".
highlight_string() {
  awk -v r="$(r_of "$1")" -v g="$(g_of "$1")" -v b="$(b_of "$1")" -v n="$2" \
    'BEGIN { printf "%.6f %.6f %.6f %s", r/255, g/255, b/255, n }'
}

title_case() {
  echo "$1" | tr '-' ' ' |
    awk '{ for (i = 1; i <= NF; i++) $i = toupper(substr($i, 1, 1)) substr($i, 2); print }'
}

# ------------------------------------------------------------------ emitters

write_ghostty() {
  cat > "$1/ghostty.conf" <<EOF
# $2 — generated from colors.toml by tools/build-themes.sh
background = $(c background)
foreground = $(c foreground)
cursor-color = $(c bright_foreground)
selection-background = $(c selection_background)
selection-foreground = $(c selection_foreground)

palette = 0=$(c background)
palette = 1=$(c red)
palette = 2=$(c green)
palette = 3=$(c yellow)
palette = 4=$(c blue)
palette = 5=$(c magenta)
palette = 6=$(c cyan)
palette = 7=$(c foreground)
palette = 8=$(c muted)
palette = 9=$(c bright_red)
palette = 10=$(c bright_green)
palette = 11=$(c bright_yellow)
palette = 12=$(c bright_blue)
palette = 13=$(c bright_magenta)
palette = 14=$(c bright_cyan)
palette = 15=$(c bright_foreground)
EOF
}

write_borders() {
  local accent muted
  accent="$(c accent)"; muted="$(c muted)"
  cat > "$1/borders.sh" <<EOF
#!/usr/bin/env bash
# $2 — generated from colors.toml by tools/build-themes.sh
options=(style=round width=5.0 hidpi=on active_color=0xff${accent#\#} inactive_color=0xff${muted#\#})
borders "\${options[@]}"
EOF
}

write_starship() {
  local dir="$1" name="$2" c_dir c_branch c_status c_success c_error c_muted
  c_dir="$(readable "$(c accent)")"
  c_branch="$(readable "$(c magenta)")"
  c_status="$(readable "$(c yellow)")"
  c_success="$(readable "$(c green)")"
  c_error="$(readable "$(c red)")"
  c_muted="$(readable "$(c muted)" 30)"

  cat > "$dir/starship.toml" <<EOF
# omacos — Starship prompt ($name)
# Generated from colors.toml by tools/build-themes.sh
# Reference: https://starship.rs/config

format = """
\$directory\\
\$git_branch\\
\$git_status\\
\$python\\
\$nodejs\\
\$rust\\
\$golang\\
\$cmd_duration\\
\$line_break\\
\$character"""

add_newline = true
palette = "omacos"

# The only theme-specific block. Every module below refers to these role names,
# so swapping themes swaps this table and nothing else.
[palettes.omacos]
dir = "$c_dir"
branch = "$c_branch"
status = "$c_status"
success = "$c_success"
error = "$c_error"
muted = "$c_muted"

[directory]
style = "bold dir"
truncation_length = 3
truncate_to_repo = true
read_only = " "

[git_branch]
symbol = " "
style = "bold branch"
format = "[\$symbol\$branch](\$style) "

[git_status]
style = "bold status"
format = '([\$all_status\$ahead_behind](\$style) )'
conflicted = "="
ahead = "⇡\${count}"
behind = "⇣\${count}"
diverged = "⇕⇡\${ahead_count}⇣\${behind_count}"
untracked = "?\${count}"
stashed = "\$\${count}"
modified = "!\${count}"
staged = "+\${count}"
renamed = "»\${count}"
deleted = "✘\${count}"

[cmd_duration]
min_time = 2000
format = "[\$duration](\$style) "
style = "muted"

[character]
success_symbol = "[❯](bold success)"
error_symbol = "[❯](bold error)"
vimcmd_symbol = "[❮](bold success)"

[python]
symbol = " "
format = '[\$symbol\$version](\$style) '
style = "status"

[nodejs]
symbol = " "
format = '[\$symbol\$version](\$style) '
style = "success"

[rust]
symbol = " "
style = "error"

[golang]
symbol = " "
style = "dir"
EOF
}

# Only for themes that do not ship their own. aether.nvim is a palette-driven
# colorscheme, so it renders any colors.toml without a per-theme plugin.
write_neovim() {
  cat > "$1/neovim.lua" <<EOF
-- $2 — generated from colors.toml by tools/build-themes.sh
return {
  {
    "bjarneo/aether.nvim",
    branch = "v3",
    name = "aether",
    priority = 1000,
    opts = {
      colors = {
        bg = "$(c background)",
        dark_bg = "$(c dark_background)",
        darker_bg = "$(c darker_background)",
        lighter_bg = "$(c lighter_background)",

        fg = "$(c foreground)",
        dark_fg = "$(c dark_foreground)",
        light_fg = "$(c light_foreground)",
        bright_fg = "$(c bright_foreground)",
        muted = "$(c muted)",

        red = "$(c red)",
        yellow = "$(c yellow)",
        orange = "$(c orange)",
        green = "$(c green)",
        cyan = "$(c cyan)",
        blue = "$(c blue)",
        magenta = "$(c magenta)",
        brown = "$(c brown)",

        bright_red = "$(c bright_red)",
        bright_yellow = "$(c bright_yellow)",
        bright_green = "$(c bright_green)",
        bright_cyan = "$(c bright_cyan)",
        bright_blue = "$(c bright_blue)",
        bright_magenta = "$(c bright_magenta)",

        accent = "$(c accent)",
        cursor = "$(c bright_foreground)",
        foreground = "$(c foreground)",
        background = "$(c background)",
        selection = "$(c selection)",
        selection_foreground = "$(c selection_foreground)",
        selection_background = "$(c selection_background)",
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "aether",
    },
  },
}
EOF
}

# Everything bin/omacos needs to dress macOS itself. Kept as shell key=values
# rather than JSON so applying a theme stays a `source`, not a parser.
write_macos_env() {
  local dir="$1" name="$2" style accent_id highlight shadow bright accent
  accent="$(c accent)"
  if [ "$(c mode)" = "light" ]; then style="Light"; else style="Dark"; fi
  accent_id="$(nearest_apple_accent "$accent")"
  highlight="$(highlight_string "$(c selection_background)" "${name// /}")"
  # Two-point ramp for the tinted Finder folder icons: shadows take the darker
  # stop, highlights the lighter one. Kept tight around the accent — widen it
  # and the folder's mid-tones wash out to near-white.
  shadow="$(mix "$accent" "#000000" 50)"
  bright="$(mix "$accent" "#ffffff" 25)"

  cat > "$dir/macos.env" <<EOF
# $name — generated from colors.toml by tools/build-themes.sh
# Sourced by bin/omacos. Values only, no logic.
OMACOS_MODE="$(c mode)"
OMACOS_INTERFACE_STYLE="$style"
OMACOS_ACCENT="$accent"
OMACOS_ACCENT_COLOR="$accent_id"
OMACOS_HIGHLIGHT_COLOR="$highlight"
OMACOS_FOLDER_SHADOW="$shadow"
OMACOS_FOLDER_HIGHLIGHT="$bright"
EOF
}

write_theme_json() {
  cat > "$1/theme.json" <<EOF
{
  "name": "$2",
  "slug": "$3",
  "mode": "$(c mode)",
  "accent": "$(c accent)",
  "background": "$(c background)",
  "foreground": "$(c foreground)"
}
EOF
}

# ---------------------------------------------------------------------- main

count=0
for dir in "$ROOT"/themes/*/; do
  slug="$(basename "$dir")"
  [[ -f "$dir/colors.toml" ]] || { echo "skip $slug — no colors.toml" >&2; continue; }

  load_colors "$dir/colors.toml"
  name="$(title_case "$slug")"

  write_ghostty    "$dir" "$name"
  write_borders    "$dir" "$name"
  write_starship   "$dir" "$name"
  write_macos_env  "$dir" "$name"
  write_theme_json "$dir" "$name" "$slug"
  [[ -f "$dir/neovim.lua" ]] || write_neovim "$dir" "$name"

  chmod 644 "$dir/borders.sh"
  count=$((count + 1))
  printf '  %-17s %-5s accent %s -> Apple %s\n' \
    "$slug" "$(c mode)" "$(c accent)" "$(nearest_apple_accent "$(c accent)")"
done

echo "Built $count themes."
