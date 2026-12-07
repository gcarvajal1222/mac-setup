# =============================================================================
# Brewfile for Gabriel's new Mac
# -----------------------------------------------------------------------------
# Homebrew reads this file with:  brew bundle --file=Brewfile
#
#   brew "x"   = command-line tool (formula)
#   cask "x"   = regular Mac app (goes into /Applications)
#
# Lines marked  # GUESS  are my guesses about what you want. To skip one, put
# a "#" at the start of its line. To add an app, find its name with
# `brew search <name>` or at https://formulae.brew.sh and add a line.
# =============================================================================

# -----------------------------------------------------------------------------
# Command-line essentials (small, safe, useful for almost everyone)
# -----------------------------------------------------------------------------
brew "git"              # Version control (newer than the one Apple ships)
brew "gh"               # GitHub from the terminal
brew "wget"             # Download files from the terminal
brew "jq"               # Read and filter JSON
brew "ripgrep"          # Very fast text search (the `rg` command)
brew "fzf"              # Fuzzy finder for files and shell history
brew "tree"             # Show folders as a tree
brew "htop"             # Better activity monitor in the terminal
brew "mas"              # Install Mac App Store apps from this file (see bottom)
brew "tmux"             # Terminal multiplexer (Agent Deck runs each session in tmux)

# -----------------------------------------------------------------------------
# Programming languages and version managers                          # GUESS
# -----------------------------------------------------------------------------
brew "mise"             # GUESS: one tool to install Node, Python, Ruby, Go... per project
brew "node"             # GUESS: JavaScript / TypeScript
brew "python@3.13"      # GUESS: Python (macOS doesn't ship a usable one)
brew "uv"               # GUESS: fast Python package/project manager
# brew "go"             # GUESS (off): Go
# brew "rust"           # GUESS (off): Rust (rustup via `brew "rustup"` is an alternative)

# -----------------------------------------------------------------------------
# Developer apps
# -----------------------------------------------------------------------------
cask "visual-studio-code"   # Code editor
vscode "anthropic.claude-code"  # Claude Code extension for VS Code (sign in with your Claude subscription, no API key)
cask "iterm2"               # GUESS: nicer terminal than the built-in Terminal app
brew "docker"               # Docker CLI only (no Docker Desktop). It runs containers through Podman below
brew "docker-compose"       # `docker compose` plugin (setup.sh tells Docker where to find it)
brew "podman"               # Podman: Docker-compatible container engine, no daemon
cask "podman-desktop"       # Podman Desktop: app to manage Podman containers and its VM
# cask "orbstack"           # (off): lighter alternative to Docker Desktop
# cask "cursor"             # GUESS (off): AI code editor
# cask "postman"            # GUESS (off): test web APIs

# -----------------------------------------------------------------------------
# Browsers
# -----------------------------------------------------------------------------
cask "google-chrome"        # GUESS
cask "firefox"              # GUESS
# cask "arc"                # GUESS (off)

# -----------------------------------------------------------------------------
# Productivity and utilities
# -----------------------------------------------------------------------------
cask "rectangle"            # Snap windows to halves/quarters with shortcuts (free)
cask "raycast"              # GUESS: better Spotlight (launcher, clipboard history)
cask "the-unarchiver"       # Opens .rar, .7z and other archives
cask "appcleaner"           # Fully removes apps and their leftover files
cask "logi-options+"        # Logitech Options+ for the Logitech mouse (needs Accessibility, Input Monitoring, Bluetooth approvals)
cask "1password"            # GUESS: password manager (swap for "bitwarden" if you prefer)
cask "notion"               # Notion desktop app (confirmed)
# cask "obsidian"           # GUESS (off): local Markdown notes

# -----------------------------------------------------------------------------
# Communication                                                       # GUESS
# -----------------------------------------------------------------------------
# cask "slack"              # (off): Gabriel said no Slack
cask "zoom"                 # GUESS
# cask "discord"            # GUESS (off)
# cask "whatsapp"           # GUESS (off)

# -----------------------------------------------------------------------------
# Media and everyday apps                                             # GUESS
# -----------------------------------------------------------------------------
cask "spotify"              # GUESS
cask "vlc"                  # Plays any video file
# cask "google-drive"       # GUESS (off)
# cask "dropbox"            # GUESS (off)

# -----------------------------------------------------------------------------
# Claude
# -----------------------------------------------------------------------------
cask "claude"               # Claude desktop app (if it was installed without brew, comment this out)
cask "claude-code"          # Claude Code CLI (`claude`); shares ~/.claude with the desktop app's Code tab
tap "asheshgoplani/tap"
brew "asheshgoplani/tap/agent-deck"  # Agent Deck: one terminal view (TUI) of all your AI agent sessions (`agent-deck`); needs tmux

# -----------------------------------------------------------------------------
# Fonts
# -----------------------------------------------------------------------------
cask "font-jetbrains-mono-nerd-font"  # Nice coding font with icons for terminals

# -----------------------------------------------------------------------------
# Mac App Store apps (need you signed in to the App Store app first)
# Find an app's number with:  mas search "<name>"
# -----------------------------------------------------------------------------
# mas "Amphetamine", id: 937984704   # GUESS (off): keep the Mac awake
# mas "Xcode", id: 497799835         # GUESS (off): only for iOS/Mac app development, ~10 GB
