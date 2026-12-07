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

## 2. Board (import it from its link)

- Ask for the GitHub Projects board URL. Offer the ones they have:
  `gh project list --owner <login> --format json` (and for each org they name).
- Import it: `deck-board-import <url>` (or `~/repos/mac-setup/agent-deck/bin/deck-board-import`).
  It reads the status field and columns, other fields, views, labels and epics in use, and the
  repos its items come from (with local clones under `~/repos`), and prints a draft workspace.
  If it can't read the board, give the user `gh auth refresh -s read:project,read:org`.
- Summarize what you found in plain words (columns, epics, labels, views, repos) and confirm the
  three columns: new issues, in progress, done. Ask, optionally, for labels every planned issue
  should get and anything else worth noting. "Later" is a fine answer.
- Once set up, the conductor keeps the board and sessions in sync (POLICY.md section 3) and
  tells the user when the board's structure changes, so they can re-run the import.

## 3. Areas (teams or kinds of work)

The import puts every repo from the board in one area called `main`. Ask how to split them.
For each area:
- Name, and the Agent Deck group. Use `parent/child` for subgroups (e.g. a team and its projects).
- One line on what the work is about.
- Its repos as `owner/name`. For each, find the local clone: look for a folder under `~/repos`
  whose `git remote get-url origin` matches. If there's none, offer to clone it with
  `gh repo clone owner/name ~/repos/<name>` and do it only on their yes.

## 4. Review, browser and conductor

- Browser access: which sites may sessions open in the user's browser (`[browser]`)? Defaults
  from the template are `github.com` and `portal.azure.com`; ask what to add or remove and which
  browser app (default "Google Chrome"). Explain that `setup-conductor.sh` will let Claude run
  only `deck-open` outside its sandbox, and deck-open refuses any other site.
- Diff editor: `vscode` (VS Code diff editor, needs `code` on PATH) or `git` (terminal).
- Conductor name: default `orchestrator` (its session is `conductor-<name>`).

## 5. Write, set up, test

1. Start from the import draft. Show the whole TOML you're about to write and wait for their OK. If a file exists, back it up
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
6. Tell them they can now change the setup from the conductor itself ("add an area for X",
   "allow this site", "change your rules to …"): it edits its private workspace, or opens a
   mac-setup PR for rules and helpers, and merges only on their yes (POLICY.md, "Improving yourself").
