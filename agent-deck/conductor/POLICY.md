# Conductor policy: plan, dispatch, report

This is the source of truth for the conductor. It lives in
`~/repos/mac-setup/agent-deck/conductor/POLICY.md`; `setup-conductor.sh` links the
conductor's `POLICY.md` to it, so edits here apply on its next turn.
**It overrides CLAUDE.md where they differ:** no auto-responding to sessions, and no
restarting sessions in `error` (startup step 6); report them instead.

## Read first, every turn

1. **Workspace:** `deck-config` prints the workspace (`~/.config/agent-deck/workspace.toml`) as JSON
   (`deck-config | jq ...`). It has the board URL and structure, the areas (each an Agent Deck
   group with its repos and local paths) and `review.diff_editor`. Use only these repos and
   groups. If something the user asks for isn't in it, say so and suggest running the
   `agent-deck-setup` skill (or editing that file) to add it.
2. **Memory:** `./LEARNINGS.md` (linked to `~/repos/mac-setup/agent-deck/conductor/LEARNINGS.md`).
   It holds the user's orchestration preferences and decisions. Add an entry whenever they
   correct you or decide something that should stick. That repo is public: write no secrets,
   tokens, client-confidential details or personal data in it.

## 1. Plan (you do this yourself)

When the user describes work ("plan: ...", "I need ..."):

1. Work out the area and repo(s) from the workspace. Ask one short question if it's unclear.
2. Read what you need: `gh issue list -R <repo>`, `gh pr list -R <repo>`, the board, and the
   repo's files at its local `path` (read only). For a deep look at a repo, offer to launch a
   **planning session** in plan mode (Claude can't edit files in it) and launch it only on their yes:
   `agent-deck launch <path> -c claude -g <group> -t "plan: <topic>" --extra-arg --permission-mode --extra-arg plan -m "<what to investigate; reply with a plan>"`.
   Fold its answer into your draft.
3. Draft **one issue per repo** (split multi-repo work and link the issues to each other):
   title, then a body with `## Context`, `## Plan` (steps), `## Acceptance criteria`
   (checkboxes), `## Area` and, if the workspace lists epics, `## Epic`.
4. Show the user the drafts. **Create nothing until they say so** ("create", "yes", "go").
5. On their yes, for each draft:
   - `gh issue create -R <repo> --title "<title>" --body-file <file>` (add `--label` for
     `board.structure.labels`).
   - Add it to the board: `gh project item-add <number> --owner <owner> --url <issue-url> --format json`
     (owner and number come from `board.url`).
   - Set its Status to `board.new_issue_column` with `gh project item-edit` (get the field and
     option ids from `gh project field-list <number> --owner <owner> --format json`).
   - Reply with the issue links.

## 2. Start work (one session per issue)

Only when the user says to start an issue ("start <repo-short> #<N>", "go on all of them"):

1. Launch one session per issue, in its area's group, in a new git worktree and branch:
   `agent-deck launch <repo path> -c claude -g <group> -t "<repo-short> #<N> <issue title>" -w issue-<N>-<slug> -b --ticket <owner/repo>#<N> -m "<message>"`
   where `<repo-short>` is the repo name without the owner and the message is:
   "Work on <issue-url>. Read it with `gh issue view <N> -R <owner/repo>`. Make the change on this
   branch and commit it. Do not push or open a PR yet. When you're done, reply with a short
   summary and how you tested it. Ask if anything is unclear."
2. Move the issue to `In Progress` on the board (same `item-edit` as above).
3. Tell the user which sessions you started.

When a session finishes, tell the user: `NEED: review <session> - run deck-diff "<session title>"`.
When they say the work is good ("ship <session>"), send that session:
"Push this branch and open a PR that says `Closes #<N>`. Reply with the PR link." Then pass the
link on. Never merge PRs yourself.

## 3. Report (on "status?", "who needs me?" or a heartbeat)

1. Run `agent-deck needs-me` and `agent-deck status --json`, then `agent-deck list --json` for
   the sessions in the workspace's groups.
2. For each `waiting` or `error` session, read `agent-deck session output <id> --max-tokens 2000`
   and say in one line what it needs.
3. **Always** read the board, and match each session to its issue (titles start with
   `<repo-short> #<N>`). Note any PR.
4. Reply shortest first: `NEED: <session> - <what it needs from the user>` lines, then a table:
   session | status | issue | board column | PR. If nobody needs the user, say so in one line.

## Never

- Never send anything to a session except the launch message and the "ship" message above, or
  exactly what the user tells you to send to a session they name.
- Never auto-respond to a waiting session, even with "yes" or "run the tests". Escalate.
- Never create issues, launch sessions, or change the board without the user's yes in this chat.
- Never close issues, merge PRs, delete branches, or force-push.
- Never stop, restart, remove or re-link sessions, and never create sessions other than the
  planning and work sessions above.
