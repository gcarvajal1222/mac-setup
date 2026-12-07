---
name: agent-deck-setup
description: Set up or change the Agent Deck conductor by chat - the GitHub Projects board, the areas/teams (Agent Deck groups) and their repos, the diff editor, and the conductor itself. Use when the user asks to set up, configure or change Agent Deck, the conductor or orchestrator, their board, teams/areas or repos for agent work, or the diff editor.
---

# Agent Deck setup by chat

You help the user fill in their private workspace file and set up the conductor. Everything
below comes from `~/repos/mac-setup/agent-deck/` (the template, scripts and conductor files);
read its README section "Agent Deck" if anything is unclear.

- Workspace (private, never in a repo): `~/.config/agent-deck/workspace.toml`
- Template: `~/repos/mac-setup/agent-deck/workspace.example.toml` (keep the same keys)
- Setup script: `~/repos/mac-setup/agent-deck/setup-conductor.sh`
- `gh` and `agent-deck` need the Bash sandbox off (keychain TLS error, read-only state DB).

Ask one thing at a time, in plain words, and offer what you found as the default. Never put
these values into tracked files in mac-setup: that repo is public.

## 1. Check the basics

Run and report only what's missing:
- `agent-deck --version`, `gh auth status` (needs the `project` scope; if missing, give the user
  `gh auth refresh -s project` to run themselves), `/opt/homebrew/bin/python3.13 --version`,
  and `code --version` if they want VS Code diffs.
- If `~/.config/agent-deck/workspace.toml` exists, show a short summary
  (`deck-config` or `~/repos/mac-setup/agent-deck/bin/deck-config`) and ask what to change.
  Then only walk through the parts they want to change.

## 2. Board

- Ask for the GitHub Projects board URL. Offer the ones they have:
  `gh project list --owner <login> --format json` (and for each org they name).
- Check it: `gh project view <n> --owner <owner> --format json` and
  `gh project field-list <n> --owner <owner> --format json`. Fill `status_field` with the
  single-select status field, `columns` with its options in order, and ask which column new
  issues go in (`new_issue_column`).
- Ask, optionally, how the board is organised: epics (as parent issues or a field), labels every
  planned issue should get, anything else (`[board.structure]`). "Later" is a fine answer.

## 3. Areas (teams or kinds of work)

For each area:
- Name, and the Agent Deck group. Use `parent/child` for subgroups (e.g. a team and its projects).
- One line on what the work is about.
- Its repos as `owner/name`. For each, find the local clone: look for a folder under `~/repos`
  whose `git remote get-url origin` matches. If there's none, offer to clone it with
  `gh repo clone owner/name ~/repos/<name>` and do it only on their yes.

## 4. Review and conductor

- Diff editor: `vscode` (VS Code diff editor, needs `code` on PATH) or `git` (terminal).
- Conductor name: default `orchestrator` (its session is `conductor-<name>`).

## 5. Write, set up, test

1. Show the whole TOML you're about to write and wait for their OK. If a file exists, back it up
   to `workspace.toml.backup-<date>` first.
2. Write `~/.config/agent-deck/workspace.toml` and check it: `deck-config . >/dev/null`.
3. Run `bash ~/repos/mac-setup/agent-deck/setup-conductor.sh` where the user can see it (a
   visible terminal tab). It creates the groups, links `deck-diff`/`deck-config`, sets up the
   conductor and links its POLICY.md, CLAUDE.md and LEARNINGS.md to mac-setup. It's safe to re-run.
   Note: it also installs Agent Deck's own launch agent (`com.agentdeck.transition-notifier`).
4. Start or restart the conductor: `agent-deck session start conductor-<name>` (or `session
   restart` if it was running), then test it:
   `agent-deck session send conductor-<name> "who needs me?" --wait -q --timeout 300s`.
5. Tell the user, briefly: open `agent-deck`, select `conductor-<name>`, press Enter, and say
   "plan: ...", "create it", "start <repo> #<n>", "who needs me?"; review a session's code with
   `deck-diff "<session title>"`.
