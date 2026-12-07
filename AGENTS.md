# AGENTS.md

Guidance for AI coding agents (Claude Code, Codex, Copilot and others) working in this repo.

## What this repo is

The **single source of truth** for setting up and maintaining Gabriel's Mac (macOS, Apple
Silicon, Homebrew at `/opt/homebrew`). It's cloned at `~/repos/mac-setup`. Any setup change
goes here: edit, commit, push. Don't keep copies of these files anywhere else on the Mac.

| Path | What it does |
|------|--------------|
| `Brewfile` | Every app and CLI tool to install (`brew bundle`). Add or remove software here. |
| `setup.sh` | One-command setup: Command Line Tools, Homebrew, the Brewfile, optional macOS tweaks, git identity. Safe to re-run. |
| `README.md` | Step-by-step for a person, including Docker-on-Podman and the security section. |
| `enable-protections.sh` | Turns on automatic macOS/App Store updates and the firewall. Run with `sudo`. |
| `security-scan.sh` | Weekly scan: `brew vulns` (known CVEs in CLI tools), `brew outdated --greedy`, `softwareupdate -l`. Notifies only on findings; report at `~/Library/Logs/security-scan-latest.txt`. |
| `launchd/com.gabriel.security-scan.plist` | Schedules the weekly scan (the day and time are in the file). Its only copy outside the repo is in `~/Library/LaunchAgents/` (launchd needs it there); re-copy and reload after changing it. |
| `verify.sh` | Read-only status check of everything above. Run it first when asked "is everything set up?" |
| `agent-deck/config.toml` | Agent Deck settings; `setup.sh` symlinks `~/.config/agent-deck/config.toml` here. |
| `agent-deck/workspace.example.toml`, `agent-deck/conductor/`, `agent-deck/bin/`, `agent-deck/setup-conductor.sh` | The Agent Deck conductor as a template: workspace template (the real one is private, at `~/.config/agent-deck/workspace.toml`), its POLICY.md, CLAUDE.md and LEARNINGS.md (memory), and the `deck-diff`/`deck-config`/`deck-board-import`/`deck-open` helpers. `setup-conductor.sh` adds `deck-open *` to Claude's `sandbox.excludedCommands` and `permissions.allow` in `~/.claude/settings.json`. Never commit real boards, repos or team names here. |
| `claude/skills/` | Claude Code skills; `setup.sh` links each into `~/.claude/skills/`. `agent-deck-setup` sets up the conductor by chat. |
| `docs/` | Guides for specific hardware and setups. |
| `pc-view/` | Source of the **PC View** artifact (scan results, terminal, Claude memory files), installable as an app from the Claude desktop app. See its README. |

Key choices already made:
- Docker: the `docker` CLI and `docker compose` only (no Docker Desktop), running on Podman
  through the docker context `podman`.
- Security scans are weekly, not daily.
- Agent Deck (`agent-deck`, with tmux) manages AI agent sessions. Its config is
  `agent-deck/config.toml` in this repo; `setup.sh` symlinks `~/.config/agent-deck/config.toml`
  to it, so edit the repo file. Keep secrets out of it: the repo is public.
- In README.md and AGENTS.md, point to the file that holds a setting (Brewfile,
  `agent-deck/config.toml`, the plist) instead of repeating its values.

## If the user has a Logitech mouse

Read [`docs/logi-mouse-window-switching.md`](docs/logi-mouse-window-switching.md) before
touching Logi Options+. It has the working button layout and Point and Scroll settings (with
screenshots) for the Logitech Lift, plus pitfalls to avoid: no macOS App Shortcuts for full
screen, and per-app Options+ profiles that override All Applications. Don't edit the Options+
`settings.db` without asking.

## Rules

1. **Ask before changing the Mac:** system settings, `defaults write`, launchd jobs, installing
   or uninstalling apps beyond what the user asked for.
2. **Run commands where the user can see them** (a visible terminal tab), not hidden. Gabriel
   likes to double-check what's run.
3. **Passwords and `sudo` are the user's:** give the exact command and let them type the
   password in their own Terminal.
4. **The repo is the source of truth:** change files here, commit and push. Don't create
   duplicates elsewhere, and point to this repo instead of copying from it.
5. After changes, `bash verify.sh` shows whether everything is still in place.
6. **PC View lives in `pc-view/`:** make every change to the PC View artifact there, commit
   and push, then republish the artifact from those files. Keep personal data out of it (the
   repo is public): the page reads memory files from the Mac at run time.

## GitHub repo settings

The repo is public. `main` is protected by the ruleset "Protect main": no deletion, no force
push, and changes need a pull request with one approval. Repo admins (Gabriel) can bypass and
push directly. Secret scanning with push protection and Dependabot alerts are on, and GitHub
Actions is turned off (there are no workflows). Only Gabriel is a collaborator.
