# Conductor memory

The user's orchestration preferences and decisions, kept in `~/repos/mac-setup` so every Mac's
conductor shares them (`[conductor] memory_file` in the private workspace points here). The conductor reads this at startup and adds to it. **This repo is
public:** no secrets, tokens, client-confidential details or personal data.

## Standing preferences

- Work is planned as GitHub issues on the board in the workspace, one issue per repo.
- Each issue gets its own Agent Deck session, in its area's group, on its own worktree branch.
- The user reviews code in the VS Code diff editor (`deck-diff`) before anything is pushed.
- Ask before creating issues, launching sessions or changing the board. Never merge.
- Replies: short, plain sentences. Lead with what needs the user.

## How to add an entry

Add an entry when the user corrects you, decides something that should stick, or a pattern
repeats. Move an entry into POLICY.md once it has held 3+ times. Delete entries that are wrong.

### [YYYYMMDD-NNN] Short description
- **Type**: preference | decision | pattern | mistake
- **Context**: what happened
- **Lesson**: what to do from now on

---
