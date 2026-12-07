#!/usr/bin/env bash
# Full installer desktop integration. Link helpers before selecting them.
configure_wezterm_desktop() {
    local repo=$1 desktop=${XDG_CURRENT_DESKTOP:-} config_home data_home state_home failed=0
    local helper desktop_entry xdg_preference window_marker

    if ! command -v wezterm >/dev/null 2>&1 || [[ -z ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]]; then
        return 0
    fi

    config_home=$(xdg_home "${XDG_CONFIG_HOME:-}" .config)
    data_home=$(xdg_home "${XDG_DATA_HOME:-}" .local/share)
    state_home=$(xdg_home "${XDG_STATE_HOME:-}" .local/state)
    helper="$config_home/xfce4/helpers.rc"
    desktop_entry=org.wezfurlong.wezterm.desktop
    xdg_preference="$config_home/xdg-terminals.list"
    window_marker="$state_home/mero-terminal/wezterm-xfce-x11"

    if [[ :${desktop^^}: == *:XFCE:* ]]; then
        if [[ ! -r "$data_home/xfce4/helpers/wezterm.desktop" ]]; then
            failed=1
        elif [[ ! -e "$helper" && ! -L "$helper" ]]; then
            mkdir -p "$(dirname "$helper")" &&
                (umask 077; set -o noclobber; printf 'TerminalEmulator=wezterm\n' > "$helper") || failed=1
        elif [[ -f "$helper" && ! -L "$helper" ]] && ! grep -Eq '^[[:space:]]*TerminalEmulator[[:space:]]*=' "$helper"; then
            mkdir -p "$CONFIG_BACKUP/xfce4" &&
                cp -p -- "$helper" "$CONFIG_BACKUP/xfce4/helpers.rc" &&
                printf '\nTerminalEmulator=wezterm\n' >> "$helper" || failed=1
        fi

        if [[ ${XDG_SESSION_TYPE:-} == x11 && -n ${DISPLAY:-} && ! -e "$window_marker" ]]; then
            mkdir -p "$(dirname "$window_marker")" && touch "$window_marker" || failed=1
        fi
    fi

    if command -v xdg-terminal-exec >/dev/null 2>&1 && [[ ! -e "$xdg_preference" && ! -L "$xdg_preference" ]]; then
        if [[ -r "$data_home/applications/$desktop_entry" ]]; then
            link_config "$repo/applications/xdg-terminals.list" "$xdg_preference" || failed=1
        else
            failed=1
        fi
    fi

    if command -v update-desktop-database >/dev/null 2>&1; then
        update-desktop-database "$data_home/applications" || failed=1
    fi
    return "$failed"
}
