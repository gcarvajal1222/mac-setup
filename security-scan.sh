#!/bin/bash
# Weekly security scan: known vulnerabilities in Homebrew tools, outdated apps,
# pending macOS updates. Shows a Mac notification only when something is found.
# Log: ~/Library/Logs/security-scan.log   Run by hand: bash ~/repos/mac-setup/security-scan.sh
set -u
eval "$(/opt/homebrew/bin/brew shellenv)"
export HOMEBREW_NO_AUTO_UPDATE=1
LOG="$HOME/Library/Logs/security-scan.log"
REPORT="$HOME/Library/Logs/security-scan-latest.txt"

{
  echo "=== Security scan $(date) ==="
  brew update --quiet >/dev/null 2>&1

  echo; echo "--- Known vulnerabilities (brew vulns) ---"
  VULNS=$(brew vulns 2>&1); echo "$VULNS"

  echo; echo "--- Outdated apps and tools (brew outdated --greedy) ---"
  OUTDATED=$(brew outdated --greedy 2>&1); echo "${OUTDATED:-none}"

  echo; echo "--- Pending macOS updates (softwareupdate -l) ---"
  SWU=$(softwareupdate -l 2>&1); echo "$SWU"
} > "$REPORT"
cat "$REPORT" >> "$LOG"

N_VULN=$(grep -ciE 'CVE-|GHSA-' "$REPORT" || true)
N_OUT=$(sed -n '/--- Outdated/,/--- Pending/p' "$REPORT" | grep -vE '^---|^none$|^$' | wc -l | tr -d ' ')
N_SWU=$(grep -c '^\* Label:' "$REPORT" || true)

if [ "$N_VULN" -gt 0 ] || [ "$N_OUT" -gt 0 ] || [ "$N_SWU" -gt 0 ]; then
  MSG="$N_VULN vulnerability findings, $N_OUT outdated apps/tools, $N_SWU macOS updates"
  osascript -e "display notification \"$MSG. Details: ~/Library/Logs/security-scan-latest.txt\" with title \"Weekly security scan\" sound name \"Basso\""
fi
