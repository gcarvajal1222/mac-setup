# PC View

A small dashboard for this Mac that runs as an app from the Claude desktop app. It has three
panels:

- **Security scan:** counts and lists what the weekly scan found (known vulnerabilities,
  outdated apps and tools, pending macOS updates) from
  `~/Library/Logs/security-scan-latest.txt`. **Run scan now** runs
  `~/repos/mac-setup/security-scan.sh`, only when you press it.
- **Terminal:** your login shell. The shortcut buttons (`verify.sh`, `brew vulns` and others)
  only type the command; nothing runs until you press Return.
- **Memory notes:** Claude memory files on this Mac, read live: `~/.claude/CLAUDE.md`,
  Claude Code project memory (`~/.claude/projects/*/memory/*.md`), and `CLAUDE.md` or
  `AGENTS.md` in each folder under `~/repos`. Nothing is baked into the page.

It's an ordinary Claude artifact that uses the artifact `desktop` capability with
`full-access` (a shell, and reading files). Files:

| File | What it is |
|------|------------|
| `index.html` | The whole page. |
| `xterm.js`, `xterm.css`, `addon-fit.js` | [xterm.js](https://github.com/xtermjs/xterm.js) 5.5.0 and its fit add-on (MIT, see `LICENSE-xterm.txt`), bundled so the page loads nothing from outside. |

## Install on another Mac

You need the Claude desktop app, signed in, and this repo cloned at `~/repos/mac-setup`
(the scan button and the `verify.sh` shortcut use that path).

**Same Claude account:** open the PC View artifact in the Claude desktop app (it's in your
artifacts list), press **Install as app**, open the app, then press **Allow access** once.

**Another account, or a fresh copy:** in the Claude desktop app, ask Claude:

> Publish the files in ~/repos/mac-setup/pc-view as an artifact titled "PC View"
> (index.html, xterm.js, xterm.css, addon-fit.js), then declare the `desktop` capability on it.

Then open it, press **Install as app**, open the app and press **Allow access**.
`full-access` is only offered on an artifact owned in your own Claude organization, so each
account publishes its own copy.

## Changing it

This folder is the source of truth. Edit the files here, commit and push, then republish the
artifact from these files (same slug) so every Mac's installed app picks up the new version.
After an update the app asks for access again once.
