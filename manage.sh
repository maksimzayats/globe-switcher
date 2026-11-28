#!/bin/bash
set -euo pipefail

source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
install_dir="$HOME/Library/Application Support/Globe Switcher"
binary="$install_dir/globe-switcher"
original_setting="$install_dir/original-fn-usage"
revision_file="$install_dir/installed-revision"
license_file="$install_dir/LICENSE"
agent_dir="$HOME/Library/LaunchAgents"
agent_plist="$agent_dir/local.globe-switcher.plist"
lock_dir="$agent_dir/.local.globe-switcher.lock"
domain="gui/$(id -u)"
service="$domain/local.globe-switcher"

lock_installation() {
    mkdir -p "$agent_dir"
    if ! mkdir "$lock_dir" 2>/dev/null; then
        echo "A Globe Switcher installation or removal is already in progress." >&2
        return 1
    fi
    trap 'rmdir "$lock_dir"' EXIT
}

agent_loaded() {
    launchctl print "$service" >/dev/null 2>&1
}

agent_running() {
    launchctl print "$service" 2>/dev/null | awk '
        $1 == "state" && $2 == "=" && $3 == "running" { running = 1 }
        END { exit !running }
    '
}

remove_file() {
    if [[ -e "$1" ]]; then
        unlink "$1"
    fi
}

restore_file() {
    if [[ -e "$1" ]]; then
        mv "$1" "$2"
    else
        remove_file "$2"
    fi
}

finish_install() {
    local result=$?
    if (( result != 0 )) && [[ "$install_started" == true ]]; then
        set +e
        if agent_loaded; then
            launchctl bootout "$service"
        fi
        if [[ -x "$stage/globe-switcher" ]]; then
            "$stage/globe-switcher" --set-fn "$previous_setting"
        else
            "$binary" --set-fn "$previous_setting"
        fi
        restore_file "$stage/previous-binary" "$binary"
        restore_file "$stage/previous-original-setting" "$original_setting"
        restore_file "$stage/previous-revision" "$revision_file"
        restore_file "$stage/previous-license" "$license_file"
        restore_file "$stage/previous-agent" "$agent_plist"
        if [[ "$was_loaded" == true ]]; then
            launchctl bootstrap "$domain" "$agent_plist"
        fi
        echo "Installation did not finish. Attempted to restore the previous setup." >&2
    fi
    find "$stage" -maxdepth 1 -type f -delete
    rmdir "$stage"
    rmdir "$lock_dir"
    exit "$result"
}

install_switcher() {
    if [[ "$(uname -m)" != arm64 ]]; then
        echo "Globe Switcher requires an Apple Silicon Mac." >&2
        return 1
    fi

    lock_installation
    mkdir -p "$install_dir"
    stage="$(mktemp -d "$install_dir/.build.XXXXXX")"
    install_started=false
    trap finish_install EXIT

    xcrun swiftc -O -parse-as-library -target arm64-apple-macos13.0 \
        "$source_dir/GlobeSwitcher.swift" -o "$stage/globe-switcher"
    codesign --verify "$stage/globe-switcher"
    "$stage/globe-switcher" --self-test
    previous_setting="$("$stage/globe-switcher" --get-fn)"
    was_loaded=false
    if agent_loaded; then
        was_loaded=true
    fi
    [[ ! -f "$binary" ]] || cp -p "$binary" "$stage/previous-binary"
    [[ ! -f "$original_setting" ]] || cp -p "$original_setting" "$stage/previous-original-setting"
    [[ ! -f "$revision_file" ]] || cp -p "$revision_file" "$stage/previous-revision"
    [[ ! -f "$license_file" ]] || cp -p "$license_file" "$stage/previous-license"
    [[ ! -f "$agent_plist" ]] || cp -p "$agent_plist" "$stage/previous-agent"

    revision="local source"
    if git -C "$source_dir" ls-files --error-unmatch GlobeSwitcher.swift >/dev/null 2>&1 &&
       git -C "$source_dir" diff --quiet HEAD -- GlobeSwitcher.swift; then
        revision="$(git -C "$source_dir" rev-parse HEAD)"
    fi
    printf '%s\n' "$revision" > "$stage/revision"
    cp "$source_dir/LICENSE" "$stage/license"
    cp "$source_dir/local.globe-switcher.plist" "$stage/agent.plist"
    /usr/libexec/PlistBuddy -c "Set :ProgramArguments:0 $binary" "$stage/agent.plist"
    plutil -lint -s "$stage/agent.plist"

    install_started=true
    if [[ "$was_loaded" == true ]]; then
        launchctl bootout "$service"
    fi
    if [[ ! -f "$original_setting" ]]; then
        printf '%s\n' "$previous_setting" > "$original_setting"
    fi
    mv "$stage/globe-switcher" "$binary"
    mv "$stage/license" "$license_file"
    mv "$stage/revision" "$revision_file"
    mv "$stage/agent.plist" "$agent_plist"
    launchctl bootstrap "$domain" "$agent_plist"

    for attempt in {1..30}; do
        if agent_running; then
            "$binary" --set-fn 0
            [[ "$("$binary" --get-fn)" == 0 ]]
            echo "Globe Switcher is running. Installed revision: $revision"
            return 0
        fi
        sleep 0.1
    done
    echo "The LaunchAgent did not start." >&2
    return 1
}

uninstall_switcher() {
    lock_installation
    if agent_loaded; then
        launchctl bootout "$service"
    fi
    if [[ -x "$binary" && -f "$original_setting" ]]; then
        local original
        original="$(cat "$original_setting")"
        "$binary" --set-fn "$original"
        [[ "$("$binary" --get-fn)" == "$original" ]]
    fi
    remove_file "$agent_plist"
    remove_file "$binary"
    remove_file "$original_setting"
    remove_file "$revision_file"
    remove_file "$license_file"
    if [[ -d "$install_dir" ]]; then
        rmdir "$install_dir" 2>/dev/null || true
    fi
    echo "Globe Switcher uninstalled."
}

case "${1:-status}" in
    install) install_switcher ;;
    uninstall) uninstall_switcher ;;
    status)
        if agent_running; then
            echo "Globe Switcher is running."
        else
            echo "Globe Switcher is stopped."
        fi
        if [[ -f "$revision_file" ]]; then
            printf 'Installed revision: %s\n' "$(cat "$revision_file")"
        fi
        ;;
    *)
        echo "Usage: $0 {install|status|uninstall}" >&2
        exit 2
        ;;
esac
