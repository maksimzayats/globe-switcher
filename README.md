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
Build a small Swift utility from scratch for my Mac. I want to tap the
Globe (Fn) key and keep typing in the next keyboard layout immediately.

Switch on key release after a tap of Fn by itself, with no input picker.
Cycle through the layouts already enabled in macOS. Preserve Fn shortcuts
such as Fn + Delete and Fn + arrow keys.

Write the source locally using macOS system frameworks. Keep the utility
offline and avoid collecting typed text. Explain any macOS permissions or
private APIs it needs.

Build it locally and set it up to start at login for my account. Include a
way to uninstall it and restore the original Fn setting. Verify that a tap
switches layouts and an Fn shortcut still works.
```

</details>

## How it works

The helper observes modifier changes and handles a short Globe tap after release. It switches through macOS text-input services and leaves the operating system to handle other Fn combinations. It uses private macOS APIs, so compatibility can change with a macOS update.

Released under the [MIT License](LICENSE).
