#!/usr/bin/env bash
# =============================================================================
# setup-conductor.sh: set up the Agent Deck conductor from your workspace file
# (~/.config/agent-deck/workspace.toml, template: agent-deck/workspace.example.toml).
# Easiest: ask Claude to "set up agent deck" (the agent-deck-setup skill writes the workspace
# and runs this).
# -----------------------------------------------------------------------------
# What it does (safe to re-run):
#   1. Links deck-diff, deck-config and deck-board-import into /opt/homebrew/bin, and
#      ~/.config/agent-deck/config.toml to agent-deck/config.toml.
#   2. Creates an Agent Deck group for every [[areas]] entry (subgroups for "a/b").
#   3. Sets up the conductor named in [conductor] with conductor/POLICY.md as its rules,
#      without the heartbeat timer or the standing-orders timer.
#   4. Links the conductor's LEARNINGS.md (its memory) to conductor/LEARNINGS.md here.
#   5. If the workspace has [browser] allowed_domains: lets Claude Code run `deck-open` outside
#      its sandbox without asking (user settings, ~/.claude/settings.json), so the conductor and
#      work sessions can open those sites. Only deck-open; it refuses every other site.
#
# Note: `agent-deck conductor setup` also installs Agent Deck's own launch agent
# (com.agentdeck.transition-notifier) that tells a conductor when its sessions change.
# Usage:  bash agent-deck/setup-conductor.sh        then: agent-deck session start conductor-<name>
# =============================================================================
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
say() { printf "\n\033[1;34m==> %s\033[0m\n" "$*"; }
cfg() { "$HERE/bin/deck-config" "$1"; }

command -v agent-deck >/dev/null || { echo "agent-deck isn't installed (brew bundle)." >&2; exit 1; }
cfg . >/dev/null   # stops here if there's no workspace file
if cfg . | grep -q '<[a-z|-]*>'; then
  echo "The workspace still has <placeholders>. Fill them in first:" >&2
  cfg . | grep -n '<[a-z|-]*>' >&2; exit 1
fi

# --- 1. Helpers on PATH -------------------------------------------------------
BIN="$(brew --prefix)/bin"
for tool in deck-diff deck-config deck-board-import deck-open; do
  if [[ "$(readlink "$BIN/$tool" 2>/dev/null)" != "$HERE/bin/$tool" ]]; then
    say "Linking $tool into $BIN"
    ln -sf "$HERE/bin/$tool" "$BIN/$tool"
  fi
done

# --- 1b. Agent Deck's own config (linked to agent-deck/config.toml, as setup.sh does) -----
CFG="$HOME/.config/agent-deck/config.toml"
if [[ "$(readlink "$CFG" 2>/dev/null)" != "$HERE/config.toml" ]]; then
  say "Linking $CFG to $HERE/config.toml"
  mkdir -p "$(dirname "$CFG")"
  [[ -e "$CFG" || -L "$CFG" ]] && mv "$CFG" "$CFG.backup-$(date +%Y%m%d-%H%M%S)"
  ln -s "$HERE/config.toml" "$CFG"
fi

# --- 2. One group per area ----------------------------------------------------
existing="$(agent-deck group list --json 2>/dev/null | jq -r '.. | objects | .path? // empty' || true)"
while IFS= read -r group; do
  [[ -z "$group" ]] && continue
  parent=""
  IFS='/' read -r -a parts <<<"$group"
  for part in "${parts[@]}"; do
    path="${parent:+$parent/}$part"
    if ! grep -qxF "$path" <<<"$existing"; then
      say "Creating group $path"
      if [[ -n "$parent" ]]; then
        agent-deck group create "$part" --parent "$parent" --max-concurrent 0
      else
        agent-deck group create "$part" --max-concurrent 0
      fi
      existing+=$'\n'"$path"
    fi
    parent="$path"
  done
done < <(cfg '.areas[]?.group')

# --- 3. The conductor -----------------------------------------------------------
NAME="$(cfg '.conductor.name')"
say "Setting up conductor '$NAME'"
# The setup asks whether to add Telegram/Slack/Discord channels: answer No.
printf 'n\n' | agent-deck conductor setup "$NAME" \
  --description "Plans work as GitHub issues, starts a session per issue, reports who needs you" \
  --instructions-md "$HERE/conductor/CLAUDE.md" --policy-md "$HERE/conductor/POLICY.md" \
  --no-heartbeat --no-orders

# --- 4. Its memory --------------------------------------------------------------
DIR="${XDG_DATA_HOME:-$HOME/.local/share}/agent-deck/conductor/$NAME"
if [[ "$(readlink "$DIR/LEARNINGS.md" 2>/dev/null)" != "$HERE/conductor/LEARNINGS.md" ]]; then
  if [[ -e "$DIR/LEARNINGS.md" && ! -L "$DIR/LEARNINGS.md" ]]; then
    mv "$DIR/LEARNINGS.md" "$DIR/LEARNINGS.md.backup-$(date +%Y%m%d-%H%M%S)"
  fi
  ln -sf "$HERE/conductor/LEARNINGS.md" "$DIR/LEARNINGS.md"
fi

# --- 5. Browser access (deck-open) ------------------------------------------------
# Claude Code's sandbox blocks opening apps. Let it run only `deck-open` outside the sandbox and
# without a prompt; deck-open itself only opens https pages on [browser] allowed_domains.
SETTINGS="$HOME/.claude/settings.json"
if [[ -n "$(cfg '.browser.allowed_domains // [] | .[]')" ]]; then
  [[ -s "$SETTINGS" ]] || echo '{}' > "$SETTINGS"
  if ! jq -e '(.sandbox.excludedCommands // []) | index("deck-open *")' "$SETTINGS" >/dev/null \
     || ! jq -e '(.permissions.allow // []) | index("Bash(deck-open *)")' "$SETTINGS" >/dev/null; then
    say "Letting Claude sessions open $(cfg '.browser.allowed_domains | join(", ")') with deck-open"
    cp "$SETTINGS" "$SETTINGS.backup-$(date +%Y%m%d-%H%M%S)"
    tmp="$(mktemp)"
    jq '.sandbox.excludedCommands = ((.sandbox.excludedCommands // []) - ["deck-open *"] + ["deck-open *"])
      | .permissions.allow = ((.permissions.allow // []) - ["Bash(deck-open *)"] + ["Bash(deck-open *)"])' \
      "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
  fi
fi

say "Done. Start it with:  agent-deck session start conductor-$NAME"
echo "Then open it in agent-deck (select conductor-$NAME, press Enter)."
