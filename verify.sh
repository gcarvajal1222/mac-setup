#!/bin/bash
# Shows the state of everything the setup touched. Read-only: changes nothing.
# Run: bash ~/repos/mac-setup/verify.sh
eval "$(/opt/homebrew/bin/brew shellenv)"
h() { printf "\n\033[1;34m== %s ==\033[0m\n" "$*"; }

h "Homebrew";            brew --version | head -1
h "Brewfile status";     brew bundle check --verbose --file="$(dirname "$0")/Brewfile"
h "Docker CLI on Podman"; docker context show; docker version --format 'client {{.Client.Version}} / server {{.Server.Version}}'; docker compose version
h "Podman VM";           podman machine list
h "Docker Desktop gone?"; ls /Applications | grep -i docker || echo "No Docker app in /Applications"; ls -l /usr/local/bin/docker* 2>/dev/null || echo "No leftover links"
h "Weekly scan schedule"; launchctl print gui/$(id -u)/com.gabriel.security-scan 2>/dev/null | grep -E 'path =|state' | head -2
h "Last scan report";    head -12 ~/Library/Logs/security-scan-latest.txt
h "FileVault";           fdesetup status
h "Firewall";            /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
h "Automatic updates";   for k in AutomaticCheckEnabled AutomaticDownload AutomaticallyInstallMacOSUpdates CriticalUpdateInstall ConfigDataInstall; do printf "%-34s %s\n" $k "$(defaults read /Library/Preferences/com.apple.SoftwareUpdate $k 2>/dev/null || echo not-set)"; done
h "Agent Deck";          agent-deck --version 2>/dev/null || echo "agent-deck not installed"; tmux -V; printf "config link -> %s\n" "$(readlink ~/.config/agent-deck/config.toml || echo 'not a link (run setup.sh)')"; grep -A1 '^\[tmux\]' ~/.config/agent-deck/config.toml 2>/dev/null || echo "no [tmux] section in ~/.config/agent-deck/config.toml"
h "Agent Deck conductor"; agent-deck conductor list 2>/dev/null | grep -v '^$' || echo "no conductor (run agent-deck/setup-conductor.sh)"; printf "deck-diff -> %s\n" "$(readlink "$(command -v deck-diff)" 2>/dev/null || echo 'not linked')"; printf "workspace: %s\n" "$(ls ~/.config/agent-deck/workspace.toml 2>/dev/null || echo 'none (ask Claude to set up agent deck)')"; printf "skill agent-deck-setup -> %s\n" "$(readlink ~/.claude/skills/agent-deck-setup || echo 'not linked (run setup.sh)')"
h "GitHub";              gh auth status 2>&1 | head -2
h "~/repos";             for d in ~/repos/*/; do printf "%-24s %s\n" "$(basename "$d")" "$(git -C "$d" log --oneline -1 2>/dev/null)"; done
