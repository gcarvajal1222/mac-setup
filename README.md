# Mac setup: how to run it

This repo is the source of truth for this Mac's setup. Change files here, commit and push; keep no copies elsewhere.
(The one exception: `~/Library/LaunchAgents/com.gabriel.security-scan.plist` is a copy of `launchd/`, because launchd needs it there.)

Two files do the work:

- **Brewfile** lists every app and tool to install. Edit it first.
- **setup.sh** installs Homebrew, then everything in the Brewfile.

## Step by step

1. **Edit the Brewfile.** Open it in TextEdit. Lines marked `GUESS` are my guesses.
   Put a `#` at the start of a line to skip it, or remove the `#` to turn an app on.
2. **Put both files in one folder,** for example `~/mac-setup` (Downloads works too).
3. **Open Terminal** (press ⌘ Space, type *Terminal*, press Return).
4. **Go to that folder:**
   ```bash
   cd ~/mac-setup
   ```
5. **Run the script:**
   ```bash
   bash setup.sh
   ```
6. **If a window asks to install "Command Line Tools",** click *Install*, wait for it
   to finish, then run `bash setup.sh` again.
7. **Type your Mac password when asked.** Nothing shows while you type; that's normal.
8. **Wait.** The first run takes 10 to 30 minutes, depending on your internet.
9. **Answer the two short questions at the end** (optional macOS tweaks, git name/email).
10. **Close and reopen Terminal,** then open each new app once to approve it.
11. **Start Podman** (one time; it creates the small Linux VM that runs containers):
    ```bash
    podman machine init
    podman machine start
    ```
12. **Let the `docker` command use Podman** (one time). There's no Docker Desktop, so
    the Docker CLI needs an engine to talk to, and Podman provides one:
    ```bash
    sudo "$(brew --prefix podman)/bin/podman-mac-helper" install
    podman machine stop && podman machine start
    ```
    Check both with `podman run hello-world` and `docker run hello-world`.
    `docker compose up` also works; the script already told Docker where the compose plugin is.

## Later

- Add an app: add a line to the Brewfile and run `brew bundle` in that folder.
- Update everything: `brew update && brew upgrade`
- See what's in the Brewfile but not installed: `brew bundle check --verbose`

## Security

- **Weekly scan** (`security-scan.sh`, scheduled by
  [`launchd/com.gabriel.security-scan.plist`](launchd/com.gabriel.security-scan.plist)): it checks Homebrew tools for
  known vulnerabilities (`brew vulns`, OSV.dev), lists outdated apps and tools
  (`brew outdated --greedy`) and pending macOS updates (`softwareupdate -l`). It shows a
  notification only when something turns up. Full report: `~/Library/Logs/security-scan-latest.txt`.
  - Install the schedule:
    ```bash
    cp launchd/com.gabriel.security-scan.plist ~/Library/LaunchAgents/
    launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.gabriel.security-scan.plist
    ```
  - Run it now: `bash security-scan.sh`
  - Note: `brew vulns` covers command-line tools only, and skips ones whose source isn't on
    GitHub, GitLab or Codeberg. Apps are covered only by the "outdated" check.
- **Automatic updates and firewall:** `sudo bash enable-protections.sh`
- **FileVault:** System Settings → Privacy & Security → FileVault.

## Docker on this Mac

Instead of `podman-mac-helper` (step 12), a Docker context works without `sudo`:
```bash
docker context create podman --docker "host=unix://$(podman machine inspect --format '{{.ConnectionInfo.PodmanSocket.Path}}')"
docker context use podman
```

## Agent Deck (AI agent sessions in one view)

The Brewfile installs [Agent Deck](https://github.com/asheshgoplani/agent-deck) and tmux.
Run `agent-deck` to open it; `Enter` opens a session, `Ctrl+Q` goes back to the list,
`n` makes a new one (pick "shell" for a plain terminal).

- **Settings:** [`agent-deck/config.toml`](agent-deck/config.toml). `setup.sh` links
  `~/.config/agent-deck/config.toml` to it, so edit the repo file, then commit and push.
  Keep secrets out of it: the repo is public.
- **Copy with Cmd+C:** works inside sessions because of the tmux setting in that file (its
  comment explains it). To scroll a session's history, press `Ctrl+B` then `[`, use the
  arrows or PageUp, and press `q` to leave.
- **Conductor (one agent that plans and runs the others):** it plans work with you, turns it
  into GitHub issues on your board, starts one session per issue (in that area's group, on its
  own branch), and tells you which sessions need you.
  - **Set it up by chat:** ask Claude to "set up agent deck". The
    [`agent-deck-setup`](claude/skills/agent-deck-setup/SKILL.md) skill (linked into
    `~/.claude/skills` by `setup.sh`) imports your board from its link
    ([`deck-board-import`](agent-deck/bin/deck-board-import)), asks for areas/teams and diff editor,
    writes your private `~/.config/agent-deck/workspace.toml`, and runs
    [`agent-deck/setup-conductor.sh`](agent-deck/setup-conductor.sh).
  - [`agent-deck/workspace.example.toml`](agent-deck/workspace.example.toml): the template
    for that file. Your real values never go in this repo.
  - [`agent-deck/conductor/`](agent-deck/conductor/): its rules (POLICY.md), instructions
    (CLAUDE.md) and memory (LEARNINGS.md, shared by every Mac; keep secrets and client details
    out, the repo is public).

  Then open `agent-deck`, select `conductor-<name>`, press Enter and talk to it: "plan: ...",
  "create it", "start <repo> #<n>", "who needs me?". Ctrl+Q goes back to the list.
  It can also change its own setup ("add an area", "allow this site", "change your rules"): it
  edits your private workspace or opens a PR here, and merges only when you say so.
- **Open web pages from sessions:** `deck-open <url>` opens a page in your browser, only for the
  sites in `[browser] allowed_domains` in your workspace (template defaults: GitHub and the Azure
  portal). Claude's sandbox blocks opening apps, so `setup-conductor.sh` lets Claude run just
  `deck-open` outside it ([`agent-deck/bin/deck-open`](agent-deck/bin/deck-open)).
- **Review a session's code:** `deck-diff "<session title or part of it>"` opens every changed
  file in the VS Code diff editor (or plain `git diff`, per `diff_editor` in your workspace).

## Docs

- [PC View: scan results, a terminal and Claude memory files in one app](pc-view/README.md)
- [Logitech mouse (Lift): button layout for Logi Options+](docs/logi-mouse-window-switching.md)
