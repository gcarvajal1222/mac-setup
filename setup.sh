#!/usr/bin/env bash
# =============================================================================
# setup.sh: one-command setup for a new Mac
# -----------------------------------------------------------------------------
# What it does, in order:
#   1. Installs Apple's Command Line Tools (needed by Homebrew and git)
#   2. Installs Homebrew, if it isn't installed yet
#   3. Installs everything listed in the Brewfile next to this script
#   4. Applies a few optional, harmless macOS settings (asks first)
#
# Safe to run again: anything already installed is skipped.
# Usage:  bash setup.sh
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BREWFILE="$SCRIPT_DIR/Brewfile"

say() { printf "\n\033[1;34m==> %s\033[0m\n" "$*"; }

# --- 0. Sanity checks --------------------------------------------------------
if [[ "$(uname)" != "Darwin" ]]; then
  echo "This script is for macOS only." >&2; exit 1
fi
if [[ ! -f "$BREWFILE" ]]; then
  echo "Can't find Brewfile next to this script ($BREWFILE)." >&2; exit 1
fi

# --- 1. Command Line Tools ---------------------------------------------------
if ! xcode-select -p >/dev/null 2>&1; then
  say "Installing Apple Command Line Tools (a window will pop up, click Install)"
  xcode-select --install || true
  echo "When that install finishes, run this script again:  bash setup.sh"
  exit 0
fi

# --- 2. Homebrew -------------------------------------------------------------
if ! command -v brew >/dev/null 2>&1; then
  say "Installing Homebrew (it will ask for your Mac password)"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Make `brew` available in this script and in every new terminal window.
if [[ -x /opt/homebrew/bin/brew ]]; then BREW=/opt/homebrew/bin/brew   # Apple Silicon (M1–M5)
else BREW=/usr/local/bin/brew; fi                                        # Older Intel Macs
eval "$("$BREW" shellenv)"
if ! grep -qs 'brew shellenv' "$HOME/.zprofile"; then
  echo "eval \"\$($BREW shellenv)\"" >> "$HOME/.zprofile"
fi

# --- 3. Apps and tools from the Brewfile -------------------------------------
say "Updating Homebrew"
brew update

say "Installing everything in the Brewfile (this can take 10–30 minutes)"
# If one app fails (e.g. a download hiccup) the rest still install; we report at the end.
if ! brew bundle --file="$BREWFILE"; then
  echo
  echo "Some items failed to install. Re-run 'bash setup.sh' to retry them," >&2
  echo "or check the names with 'brew search <name>'." >&2
fi

# --- 3b. Make `docker compose` work ------------------------------------------
# Homebrew puts the compose plugin in its own folder; Docker must be told to look there.
PLUGIN_DIR="$(brew --prefix)/lib/docker/cli-plugins"
DOCKER_CFG="$HOME/.docker/config.json"
if [[ -d "$PLUGIN_DIR" ]] && command -v jq >/dev/null 2>&1; then
  mkdir -p "$HOME/.docker"
  [[ -s "$DOCKER_CFG" ]] || echo '{}' > "$DOCKER_CFG"
  if ! jq -e --arg d "$PLUGIN_DIR" '(.cliPluginsExtraDirs // []) | index($d)' "$DOCKER_CFG" >/dev/null; then
    say "Pointing Docker at the compose plugin"
    tmp="$(mktemp)"
    jq --arg d "$PLUGIN_DIR" '.cliPluginsExtraDirs = ((.cliPluginsExtraDirs // []) + [$d])' "$DOCKER_CFG" > "$tmp" && mv "$tmp" "$DOCKER_CFG"
  fi
fi

# --- 3c. Agent Deck config ------------------------------------------------------
# Link ~/.config/agent-deck/config.toml to agent-deck/config.toml in this repo, so the repo
# stays the only copy. An existing real file is kept as config.toml.backup-<date-time>.
AGENT_DECK_SRC="$SCRIPT_DIR/agent-deck/config.toml"
AGENT_DECK_CFG="$HOME/.config/agent-deck/config.toml"
if [[ -f "$AGENT_DECK_SRC" && "$(readlink "$AGENT_DECK_CFG" 2>/dev/null)" != "$AGENT_DECK_SRC" ]]; then
  say "Agent Deck: linking its config to $AGENT_DECK_SRC"
  mkdir -p "$(dirname "$AGENT_DECK_CFG")"
  if [[ -e "$AGENT_DECK_CFG" || -L "$AGENT_DECK_CFG" ]]; then
    backup="$AGENT_DECK_CFG.backup-$(date +%Y%m%d-%H%M%S)"
    mv "$AGENT_DECK_CFG" "$backup"
    echo "Your old Agent Deck config is saved as $backup"
  fi
  ln -s "$AGENT_DECK_SRC" "$AGENT_DECK_CFG"
fi

# --- 3d. Claude skills ------------------------------------------------------------
# Link each skill in claude/skills/ into ~/.claude/skills/ (e.g. agent-deck-setup, which sets up
# the Agent Deck conductor by chat: ask Claude to "set up agent deck").
mkdir -p "$HOME/.claude/skills"
for skill in "$SCRIPT_DIR"/claude/skills/*/; do
  skill="${skill%/}"; dest="$HOME/.claude/skills/$(basename "$skill")"
  if [[ "$(readlink "$dest" 2>/dev/null)" != "$skill" ]]; then
    say "Claude skill: linking $(basename "$skill")"
    [[ -e "$dest" || -L "$dest" ]] && mv "$dest" "$dest.backup-$(date +%Y%m%d-%H%M%S)"
    ln -s "$skill" "$dest"
  fi
done

# --- 3e. Agent Deck conductor -----------------------------------------------------
# Needs your workspace file (~/.config/agent-deck/workspace.toml). Without it, ask Claude to
# "set up agent deck" after this script finishes.
if command -v agent-deck >/dev/null 2>&1 && [[ -f "$HOME/.config/agent-deck/workspace.toml" ]]; then
  read -r -p $'\nSet up the Agent Deck conductor from your workspace file? [y/N] ' ans
  if [[ "${ans:-N}" =~ ^[Yy]$ ]]; then bash "$SCRIPT_DIR/agent-deck/setup-conductor.sh"; fi
fi

# --- 4. Optional macOS preferences -------------------------------------------
read -r -p $'\nApply a few handy macOS settings (Finder shows file extensions,\nfaster key repeat, screenshots saved to ~/Screenshots)? [y/N] ' ans
if [[ "${ans:-N}" =~ ^[Yy]$ ]]; then
  say "Applying macOS settings"
  defaults write NSGlobalDomain AppleShowAllExtensions -bool true   # Show .pdf, .zip etc.
  defaults write com.apple.finder ShowPathbar -bool true            # Path bar at bottom of Finder
  defaults write NSGlobalDomain KeyRepeat -int 2                    # Faster key repeat
  defaults write NSGlobalDomain InitialKeyRepeat -int 15            # Shorter delay before repeat
  mkdir -p "$HOME/Screenshots"
  defaults write com.apple.screencapture location -string "$HOME/Screenshots"
  killall Finder SystemUIServer 2>/dev/null || true
  echo "Done. Key-repeat changes apply after you log out and back in."
fi

# --- 5. Git identity (asks; skip by pressing Enter) ---------------------------
if [[ -z "$(git config --global user.name || true)" ]]; then
  read -r -p $'\nYour name for git commits (Enter to skip): ' gname
  [[ -n "$gname" ]] && git config --global user.name "$gname"
  read -r -p 'Your email for git commits (Enter to skip): ' gmail
  [[ -n "$gmail" ]] && git config --global user.email "$gmail"
fi

say "All done!"
cat <<'MSG'
Next steps you'll do by hand:
  • Open each new app once so macOS can approve it.
  • Sign in to GitHub from the terminal:  gh auth login
  • Set up Podman's Linux VM (one time):  podman machine init && podman machine start
  • Let the docker command use Podman (one time):
      sudo "$(brew --prefix podman)/bin/podman-mac-helper" install
      podman machine stop && podman machine start
  • Close and reopen Terminal so `brew` is on your PATH everywhere.
  • Agent Deck conductor: ask Claude to "set up agent deck" (the agent-deck-setup skill).
MSG
