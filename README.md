# Globe Switcher

Tap the Globe (Fn) key to switch between your enabled macOS keyboard layouts. The switch happens when you release the key, without opening the centre-screen input picker. Fn combinations such as Fn + Delete and Fn + arrow keys still work.

![The macOS Input menu switches from US to GB and TextEdit types a pound sign.](screenshots/fn-switch.gif)

In this recording, **Shift + 3** was sent **45 ms** after releasing **Fn** and typed **£** in TextEdit.

## Install from source

You need an Apple Silicon Mac running macOS 13 or later, the Xcode Command Line Tools, and at least two enabled input sources in System Settings → Keyboard → Text Input.

```sh
git clone https://github.com/maksimzayats/globe-switcher.git
cd globe-switcher
./manage.sh install
```

The installer compiles the Swift source locally, runs a self-test, and sets up a LaunchAgent for your account. It starts at login and uses the layouts already enabled on your Mac. A normal installation requires neither Accessibility nor Input Monitoring permission.

Run `./manage.sh status` to see the running state and installed commit. To update, review and check out the revision you want, then run `./manage.sh install` again. The installed helper makes no network requests and has no automatic updater.

Run `./manage.sh uninstall` to stop the helper, remove its files, and restore the original macOS Globe-key action.

## Build it yourself

Give this prompt to a coding agent to build your own version from scratch.

<details>
<summary>Prompt for a coding agent</summary>

```text
Build a small Swift utility from scratch for my Mac. A solo tap of Globe (Fn)
should cycle to the next enabled keyboard layout immediately on release,
without opening an input picker.

1. Detect the tap. Start with an AppKit global monitor for .flagsChanged.
   Look for kVK_Function and track the .function flag on press and release.
   Cancel the tap if I hold Fn past the tap threshold, hold another modifier,
   or press another key while Fn is down. Use event timing, for example
   CGEventSource.secondsSinceLastEventType, to detect intervening key presses
   without reading typed text. Let macOS handle Fn + Delete and Fn + arrow keys.

2. Switch the layout. Use Text Input Source Services to list enabled,
   selectable keyboard input sources. Read the current source at each tap,
   match it by input-source ID, and try TISSelectInputSource for the next one.
   Wrap back to the first source at the end. Skip the switch if fewer than
   two sources are available. Start the switch on release without a timer.

3. Handle the built-in action. Save the current “Press Globe key to” setting.
   Use “Do Nothing” for the standalone tap so macOS and the helper do not
   both switch layouts. Keep Globe mapped as a modifier. Confirm that Fn
   events still arrive with that setting on this Mac. Explain any extra
   permissions or private APIs the working approach requires.

4. Build and install. Compile locally with swiftc and use a per-user
   LaunchAgent for startup at login. Keep the utility offline and avoid
   recording keystrokes. Provide status and uninstall commands. Restore the
   original Globe setting if setup fails or when I uninstall the helper.

5. Test the result. In TextEdit, tap Fn and immediately type a character
   that differs between my layouts. Check that the first character uses the
   new layout. If the character is wrong despite the menu bar changing,
   check how the new source reaches the focused app. Also test rapid taps,
   a long hold, and Fn + Delete. Report what you verified on this Mac.
```

</details>

## How it works

The helper observes modifier changes and handles a short Globe tap after release. It switches through macOS text-input services and leaves the operating system to handle other Fn combinations. It uses private macOS APIs, so compatibility can change with a macOS update.

Released under the [MIT License](LICENSE).
