#!/usr/bin/env bash
# Wire up agent CLIs and the omacos agent skill.

# Lazy launcher stubs: nothing downloads until the command is actually run.
mkdir -p "$HOME/.local/bin"

make_stub() {
  local cmd="$1" pkg="$2"
  local stub="$HOME/.local/bin/$cmd"
  [[ -e "$stub" ]] && { info "$cmd stub exists"; return 0; }
  cat > "$stub" <<STUB
#!/usr/bin/env bash
# omacos lazy launcher for $cmd — fetches $pkg on first use.
exec npx --yes $pkg "\$@"
STUB
  chmod +x "$stub"
  ok "Created lazy launcher: $cmd"
}

# Claude Code comes from the Homebrew cask (auto-updating), so no stub for it.
make_stub codex   "@openai/codex"
make_stub gemini  "@google/gemini-cli"
make_stub copilot "@github/copilot"

# Install the omacos agent skill into every harness that looks for skills.
skill_src="$OMACOS_ROOT/skills/omacos"
for skill_dir in "$HOME/.claude/skills" "$HOME/.codex/skills" "$HOME/.agents/skills"; do
  mkdir -p "$skill_dir"
  link_path "$skill_src" "$skill_dir/omacos"
done

if have ollama; then
  info "Ollama installed. Pull a model with:  ollama pull qwen3:30b"
fi

ok "AI tooling ready — run 'claude' to authenticate"
