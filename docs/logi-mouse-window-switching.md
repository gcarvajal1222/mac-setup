# Window switching with a Logitech mouse (Logi Options+)

Lessons from setting this up on a previous Mac, cleaned up for this repo.
Logi Options+ is installed by the Brewfile (`cask "logi-options+"`).

## 0. Before you start

1. Install: `brew install --cask logi-options+` (asks for your Mac password).
2. Open **Logi Options+** and approve what macOS asks for, under
   System Settings → Privacy & Security: **Accessibility**, **Input Monitoring**, **Bluetooth**.
   Without Accessibility and Input Monitoring, button shortcuts silently do nothing.
3. Make sure the space-switching shortcuts are on (they are by default):
   System Settings → Keyboard → Keyboard Shortcuts → Mission Control →
   "Move left a space" (⌃←) and "Move right a space" (⌃→).
   Check from Terminal: `defaults read com.apple.symbolichotkeys AppleSymbolicHotKeys | grep -A3 -E '^ *(79|81) ='` shows `enabled = 1`.

## 1. The working setup

In Logi Options+ → your mouse → **Buttons**, with the **All Applications** profile selected:

| Button        | Action                                   | Effect                                  |
|---------------|------------------------------------------|-----------------------------------------|
| Extra button  | Keyboard shortcut → **Ctrl+Cmd+F**       | Toggle full screen (both directions)    |
| Thumb forward | Keyboard shortcut → **Ctrl+Right**       | Next full-screen app / desktop (space)  |
| Thumb back    | Keyboard shortcut → **Ctrl+Left**        | Previous full-screen app / desktop      |

Record the shortcuts using the **Mac's built-in keyboard**. Cheap 2.4 GHz wireless keyboards
often can't register 3-key combos (key ghosting). That doesn't matter for the mouse, since
Options+ synthesizes the keystroke itself, but you can't *record* the combo from that keyboard.

## 2. Keyboards that ghost

Some cheap Windows-layout keyboards can't send certain 3-key combos (a hardware limit; no
setting fixes it). Test each layer: modifiers alone (Win+C copies → Win sends Cmd), a 2-key
combo (Ctrl+Right switches spaces), then the 3-key combo. If the parts work but the combo
doesn't, it's ghosting.

It's livable because of the division of labor:
- 2-key shortcuts still work (Ctrl+Left/Right, Cmd+Tab, copy/paste).
- The mouse carries the 3-key combos (Options+ sends Ctrl+Cmd+F regardless of the keyboard).
- If a 3-key combo must come from the keyboard: **Karabiner-Elements** (free) can map one unused
  key to the full combo below the level where ghosting happens. Don't use macOS App Shortcuts
  for this (see Trap 1).

If ghosting is daily friction, replace the keyboard: Logitech MX Keys / MX Keys Mini (pairs
with Options+), or an Apple Magic Keyboard (Touch ID for sudo prompts; Globe+F = full screen
even in apps without the menu item, see Trap 3).

## Trap 1: don't remap Enter Full Screen to a custom shortcut

Tempting workaround: a custom App Shortcut (System Settings → Keyboard → App Shortcuts →
"Enter Full Screen" = Ctrl+F11, or `defaults write -g NSUserKeyEquivalents ...`). **Don't.**

1. Custom menu shortcuts **replace** the native one: Ctrl+Cmd+F stops working in that app.
2. **Chrome ignores custom menu shortcuts**, so in Chrome *neither* works. Escape still exits
   full screen, but nothing enters it. Electron apps such as VS Code honor the custom one,
   which makes the failure look random.

Clean up if you went down this road, then fully quit and reopen the affected apps:

```bash
defaults read -g NSUserKeyEquivalents          # see what's mapped
defaults delete com.google.Chrome NSUserKeyEquivalents
defaults delete -g NSUserKeyEquivalents        # removes ALL custom App Shortcuts; re-add any you want
```

## Trap 2: Options+ per-app profiles override your buttons

Options+ auto-creates app profiles for **Chrome, Safari, Word, Excel, PowerPoint and Teams**
with Logitech's defaults (browser Back/Forward, Office Undo/Redo, Teams mic toggle). These
**override the All Applications assignments**, so your buttons silently do something else in
exactly those apps. The UI can also get out of sync: the Chrome profile may not show in the app
bar, yet adding Chrome fails with "selected profile is already enabled."

Fixes, in order of preference:

1. **Options+ UI:** on the Buttons page, pick the app's profile in the application bar at the top,
   then either set the same three assignments there or remove the profile.
2. **Last resort, only if the UI won't show the profile:** the settings live in a SQLite database,
   `~/Library/Application Support/LogiOptionsPlus/settings.db`, as JSON under keys like
   `profile-application_id_google_chrome` in the single-row `data` table.
   To edit safely: back up the db; stop the agent with
   `launchctl bootout gui/$(id -u)/com.logi.cp-dev-mgr` (plain `pkill` won't stick, launchd
   restarts it); copy the global profile's `assignments` entries for the relevant `slotId`s into
   the app profile; restart with
   `launchctl bootstrap gui/$(id -u) /Library/LaunchAgents/com.logi.optionsplus.plist`.
   Keystroke encoding: HID usage codes, modifiers `224`=Ctrl, `225`=Shift, `226`=Opt, `227`=Cmd
   (Ctrl+Cmd+F = `{"code": 9, "modifiers": [224, 227]}`).

## Trap 3: some apps have no Enter Full Screen menu item (Claude Desktop)

Ctrl+Cmd+F triggers the app's **View → Enter Full Screen** menu item. Apps without that item,
**Claude Desktop** among them, ignore the shortcut no matter what sends it. Workarounds:

- The **green button** (top-left of the window). Full-screen the app once; it becomes a space,
  and mouse-button / Ctrl+arrow switching works with it from then on.
- **Globe/Fn + F** on Apple keyboards (system-level, doesn't depend on the app's menu).
- Heavier: BetterTouchTool / Hammerspoon via the accessibility API. Overkill for one app.

## Debugging checklist when a button "doesn't work"

Work through these in order; each isolates one layer:

1. Does the **native shortcut work from the built-in keyboard** in that app?
   No → macOS/app problem: Trap 1 if it used to work, Trap 3 if View has no Enter Full Screen.
2. Does the **button work in another app**, such as Finder?
   No → assignment or permissions: check Accessibility and Input Monitoring for Options+.
3. Works elsewhere but not in one app → a **per-app profile is shadowing you** (Trap 2).
4. Chrome's Escape exits full screen natively, so "exit works but enter doesn't" is a Trap 1 sign.
