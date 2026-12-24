# Optional tools, shared by Bash and Zsh. Each part does nothing if the tool is absent.

# 1Password shell plugins
if command -v op >/dev/null; then
  load_config "$HOME/.config/op/plugins.sh"
fi

# dcg: warn if its hook was silently removed from Claude Code settings
if command -v dcg >/dev/null && command -v jq >/dev/null && [ -f "$HOME/.claude/settings.json" ]; then
  if ! jq -e '.hooks.PreToolUse[]? | select(.hooks[]?.command | test("dcg$"))' \
    "$HOME/.claude/settings.json" >/dev/null 2>&1; then
    printf '\033[1;33m[dcg] Hook missing from ~/.claude/settings.json. Run: dcg install\033[0m\n'
  fi
fi
