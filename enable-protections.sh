#!/bin/bash
# Turns on automatic updates and the built-in firewall. Run with: sudo bash ~/repos/mac-setup/enable-protections.sh
set -e
P=/Library/Preferences/com.apple.SoftwareUpdate
defaults write $P AutomaticCheckEnabled -bool true            # Check for updates
defaults write $P AutomaticDownload -bool true                # Download new updates
defaults write $P AutomaticallyInstallMacOSUpdates -bool true # Install macOS updates
defaults write $P CriticalUpdateInstall -bool true            # Security responses and system files
defaults write $P ConfigDataInstall -bool true                # XProtect / malware definitions
defaults write /Library/Preferences/com.apple.commerce AutoUpdate -bool true  # App Store apps
/usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on
echo "Done: automatic updates on, firewall on."
