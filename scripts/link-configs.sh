#!/usr/bin/env bash
# Shared by both installers. Never replace an existing config without a backup.
link_config() {
    local source=$1 destination=$2 relative
    [[ -e "$source" || -L "$source" ]] || { printf 'Missing config: %s\n' "$source" >&2; return 1; }
    if [[ -L "$destination" && $(readlink -f "$destination") == "$(readlink -f "$source")" ]]; then
        return 0
    fi
    mkdir -p "$(dirname "$destination")" || return 1
    if [[ -e "$destination" || -L "$destination" ]]; then
        relative=${destination#"$HOME/"}
        mkdir -p "$CONFIG_BACKUP/$(dirname "$relative")" || return 1
        mv -- "$destination" "$CONFIG_BACKUP/$relative" || return 1
    fi
    ln -s -- "$source" "$destination"
}

xdg_home() {
    if [[ $1 = /* ]]; then
        printf '%s\n' "$1"
    else
        printf '%s\n' "$HOME/$2"
    fi
}

# Match Atuin 18.25's Linux config path precedence, including legacy installs.
atuin_config_path() {
    local modern="$HOME/.atuin/config.toml" legacy_base="$HOME/.config" legacy
    [[ ${XDG_CONFIG_HOME:-} = /* ]] && legacy_base=$XDG_CONFIG_HOME
    legacy="$legacy_base/atuin/config.toml"
    if [[ -n ${ATUIN_CONFIG_DIR:-} ]]; then
        printf '%s\n' "$ATUIN_CONFIG_DIR/config.toml"
    elif [[ ${ATUIN_HOME:-} = /* ]]; then
        printf '%s\n' "$ATUIN_HOME/config.toml"
    elif [[ ! -e "$modern" && ( -e "$legacy" || -e "$HOME/.config/atuin/config.toml" ) ]]; then
        printf '%s\n' "$legacy"
    else
        printf '%s\n' "$modern"
    fi
}

link_all_configs() {
    local repo=$1 entry source target failed=0 atuin_config config_home data_home
    CONFIG_BACKUP="${CONFIG_BACKUP:-$HOME/mero_terminal_backup/$(date +%Y%m%d_%H%M%S)_$$}"
    config_home=$(xdg_home "${XDG_CONFIG_HOME:-}" .config)
    data_home=$(xdg_home "${XDG_DATA_HOME:-}" .local/share)
    atuin_config=$(atuin_config_path)
    # Existing local settings can include custom sync addresses, data paths and filters.
    if [[ -e "$atuin_config" || -L "$atuin_config" ]] &&
        [[ $(readlink -f -- "$atuin_config") != "$(readlink -f -- "$repo/atuin/config.toml")" ]]; then
        printf 'Keeping local Atuin config at %s. See README.md for the Threads policy.\n' "$atuin_config"
    else
        link_config "$repo/atuin/config.toml" "$atuin_config" || failed=1
    fi
    while IFS='|' read -r source target; do
        [[ -n "$source" ]] || continue
        link_config "$repo/$source" "$HOME/$target" || failed=1
    done <<'LINKS'
codex/config.toml|.codex/config.toml
bashrc|.bashrc
profile|.profile
bash-preexec.sh|.bash-preexec.sh
tmux.conf|.tmux.conf
nvim|.config/nvim
yazi|.config/yazi
herdr/config.toml|.config/herdr/config.toml
superfile/config.toml|.config/superfile/config.toml
superfile/hotkeys.toml|.config/superfile/hotkeys.toml
lazygit|.config/lazygit
oh-my-posh|.config/oh-my-posh
fastfetch|.config/fastfetch
starship.toml|.config/starship.toml
pi/atuin-mcp.mjs|.config/mero/pi-atuin-mcp.mjs
opencode/opencode.json|.config/opencode/opencode.json
aichat/config.yaml|.config/aichat/config.yaml
aichat/roles/coder.md|.config/aichat/roles/coder.md
aichat/roles/suzy-brain.md|.config/aichat/roles/suzy-brain.md
antigravity/config.json|.gemini/config/config.json
antigravity/mcp_config.json|.gemini/config/mcp_config.json
antigravity/hooks.json|.gemini/config/hooks.json
antigravity/skills.json|.gemini/config/skills.json
antigravity/plugins.json|.gemini/config/plugins.json
antigravity/rules|.gemini/config/rules
antigravity/skills|.gemini/config/skills
antigravity/plugins|.gemini/config/plugins
LINKS
    link_config "$repo/wezterm" "$config_home/wezterm" || failed=1
    link_config "$repo/xfce/helpers/wezterm.desktop" "$data_home/xfce4/helpers/wezterm.desktop" || failed=1
    link_config "$repo/applications/org.wezfurlong.wezterm.desktop" "$data_home/applications/org.wezfurlong.wezterm.desktop" || failed=1
    # Repository helper scripts stay available even when their underlying tools aren't.
    for entry in "$repo"/bin/*; do
        [[ -f "$entry" ]] || continue
        # Prefer the Codex-specific launcher once, avoiding link churn on reruns.
        [[ -f "$repo/codex/bin/${entry##*/}" ]] && continue
        link_config "$entry" "$HOME/.local/bin/${entry##*/}" || failed=1
    done
    for entry in "$repo"/codex/bin/*; do
        [[ -f "$entry" ]] || continue
        link_config "$entry" "$HOME/.local/bin/${entry##*/}" || failed=1
    done
    return "$failed"
}
