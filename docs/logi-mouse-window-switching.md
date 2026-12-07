# Window switching with a Logitech mouse (Logi Options+)

Mouse: **Logitech Lift** (vertical). Logi Options+ is installed by the Brewfile
(`cask "logi-options+"`).

## Setup

1. Install: `brew install --cask logi-options+` (asks for your Mac password).
2. Open **Logi Options+** and approve what macOS asks for, under
   System Settings → Privacy & Security: **Accessibility**, **Input Monitoring**, **Bluetooth**.
   Without Accessibility and Input Monitoring, button actions silently do nothing.
3. In Options+ → your mouse → **Buttons**, with the **All Applications** profile selected,
   assign the buttons as below.

## Final working layout

![Logi Lift button layout](logi-lift-buttons.png)

| Button                   | Action               |
|--------------------------|----------------------|
| SmartWheel click         | Maximize window      |
| Thumb button (upper)     | Desktop left         |
| Thumb button (lower)     | Desktop right        |
| Top button (behind wheel)| Change pointer speed |

## Point and scroll

![Logi Lift point and scroll settings](logi-lift-point-and-scroll.png)

In Options+ → your mouse → **Point and Scroll**:

| Setting                          | Value                          |
|----------------------------------|--------------------------------|
| Scroll wheel                     | Speed 50%, direction Standard  |
| Horizontal scrolling (upper thumb button) | On                    |
| Horizontal scrolling (lower thumb button) | On                    |
| Pointer speed                    | 67%                            |

The button actions above are built-in Options+ actions, so no keyboard shortcuts need to be recorded. This
layout replaces the earlier keyboard-shortcut approach (Ctrl+Cmd+F / Ctrl+←/→), which
needed workarounds.

## Things to avoid (lessons from the earlier setup)

- **Don't add a custom macOS App Shortcut for "Enter Full Screen"** (System Settings →
  Keyboard → App Shortcuts, or `defaults write -g NSUserKeyEquivalents`). It replaces the
  native Ctrl+Cmd+F, and Chrome ignores custom menu shortcuts, so full screen breaks there.
  Undo with `defaults delete -g NSUserKeyEquivalents` and restart the affected apps.
- **Options+ creates per-app profiles** (Chrome, Safari, Word, Excel, PowerPoint, Teams)
  that override All Applications. If a button acts differently in one app, pick that app's
  profile in the bar on the Buttons page and mirror the layout or remove the profile.
- **Claude Desktop has no Enter Full Screen menu item.** Use the green window button to
  full-screen it once; desktop switching works with it after that.
