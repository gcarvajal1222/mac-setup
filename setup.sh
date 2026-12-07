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

# --- 3d. Agent Deck kit (conductor, setup skill, deck-* commands) ------------------
# Lives in its own repo: https://github.com/gcarvajal1222/agent-deck-kit. Installed as a Claude
# Code plugin; your private settings stay in ~/.config/agent-deck/workspace.toml. Its deck-setup
# installs default Agent Deck settings (~/.config/agent-deck/config.toml) if there are none.
if command -v claude >/dev/null 2>&1; then
  if ! claude plugin list 2>/dev/null | grep -q 'agent-deck-kit'; then
    say "Installing the agent-deck-kit Claude plugin"
    claude plugin marketplace add gcarvajal1222/agent-deck-kit || true
    claude plugin install agent-deck-kit@agent-deck-kit || true
  fi
fi
# The kit's own commands, from PATH or else the newest installed plugin version.
kit_cmd() { command -v "$1" || ls -d "$HOME"/.claude/plugins/cache/agent-deck-kit/agent-deck-kit/*/bin/"$1" 2>/dev/null | sort -V | tail -1 || true; }
# Everything the kit needs (its own Brewfile: agent-deck, gh, jq, git, its pinned Python,
# github-mcp-server), so every Mac has the same versions the kit is tested with.
doctor_cmd="$(kit_cmd deck-doctor)"
if [[ -n "$doctor_cmd" ]]; then
  say "Installing what the Agent Deck kit needs"
  "$doctor_cmd" --install || echo "Some kit dependencies are missing; run deck-doctor to see which." >&2
fi
# Default Agent Deck settings from the kit, if you have none yet (never overwrites yours).
defaults_cmd="$(kit_cmd deck-defaults)"
if [[ -n "$defaults_cmd" ]]; then "$defaults_cmd"; fi
if command -v agent-deck >/dev/null 2>&1 && command -v deck-setup >/dev/null 2>&1 \
   && [[ -f "$HOME/.config/agent-deck/workspace.toml" ]]; then
  read -r -p $'\nSet up the Agent Deck conductor from your workspace file (deck-setup)? [y/N] ' ans
  if [[ "${ans:-N}" =~ ^[Yy]$ ]]; then deck-setup; fi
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
  • Agent Deck conductor: ask Claude to "set up agent deck" (agent-deck-kit plugin).
MSG
