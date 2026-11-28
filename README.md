# Globe Switcher

Tap the Globe (Fn) key to switch between your enabled macOS keyboard layouts. The switch happens when you release the key, without opening the centre-screen input picker. Fn combinations such as Fn + Delete and Fn + arrow keys still work.

![The macOS Input menu switches from US to GB and TextEdit types a pound sign.](screenshots/fn-switch.gif)

In this recording, **Shift + 3** was sent **45 ms** after releasing **Fn** and typed **£** in TextEdit.

## Build it yourself

You need an Apple Silicon Mac running macOS 13 or later, the Xcode Command Line Tools, and at least two enabled input sources in System Settings → Keyboard → Text Input.

```sh
git clone https://github.com/maksimzayats/globe-switcher.git
cd globe-switcher
./manage.sh install
```

The installer compiles the Swift source locally, runs a self-test, and sets up a LaunchAgent for your account. It starts at login and uses the layouts already enabled on your Mac. A normal installation requires neither Accessibility nor Input Monitoring permission.

<details>
<summary>Build with a coding agent</summary>

```text
Build and install Globe Switcher on this Mac from source.
https://github.com/maksimzayats/globe-switcher

Use my existing checkout of that repository or clone it using my GitHub access.
Check for Apple Silicon, macOS 13 or later, the Xcode Command Line Tools, and
at least two enabled keyboard layouts.

Review GlobeSwitcher.swift and manage.sh. Run ./manage.sh install to compile
the helper locally and start its user LaunchAgent. Keep my current keyboard
layouts. Verify that ./manage.sh status reports the helper is running, then
tell me which commit is installed and how to uninstall it.
```

</details>

Run `./manage.sh status` to see the running state and installed commit. To update, review and check out the revision you want, then run `./manage.sh install` again. The installed helper makes no network requests and has no automatic updater.

Run `./manage.sh uninstall` to stop the helper, remove its files, and restore the original macOS Globe-key action.

## How it works

The helper observes modifier changes and handles a short Globe tap after release. It switches through macOS text-input services and leaves the operating system to handle other Fn combinations. It uses private macOS APIs, so compatibility can change with a macOS update.

Released under the [MIT License](LICENSE).
