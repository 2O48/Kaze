#!/usr/bin/env bash
#
# Installs or uninstalls the Kaze icon themes.
# Run it without arguments for a menu, or see ./optional.sh --help

set -euo pipefail

THEMES=(Kaze-dark Kaze-light Kaze-twilight)
# Only used by Dolphin, see sidebar_icons
SIDEBAR_THEMES=("${THEMES[@]/%/-sidebar}")
ALL_THEMES=("${THEMES[@]}" "${SIDEBAR_THEMES[@]}")
SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
LOCAL_DIR="${XDG_DATA_HOME:-${HOME:?HOME is not set}/.local/share}/icons"
# /usr/share belongs to the package manager, so stay out of it
SYSTEM_DIR="/usr/local/share/icons"

usage() {
    cat <<EOF
Usage: ./optional.sh [command]

Without a command, a menu is shown.

Commands:
  install             Install for the current user
  install --system    Install for all users (asks for admin rights)
  uninstall           Uninstall for the current user
  uninstall --system  Uninstall for all users (asks for admin rights)
  sidebar             Also make drives and your own folders monochrome in
                      Dolphin's sidebar, at every size (optional)
  sidebar --undo      Go back to the default sidebar icons
  -h, --help          Show this help

Current user: $LOCAL_DIR
All users:    $SYSTEM_DIR
EOF
}

die() {
    echo "Error: $*" >&2
    exit 1
}

# Pick the folder for a scope, and how to get write access to it
AS_ROOT=()
use_scope() {
    AS_ROOT=()
    if [[ $1 == system ]]; then
        TARGET_DIR=$SYSTEM_DIR
        if (( EUID != 0 )); then
            if command -v sudo >/dev/null; then
                AS_ROOT=(sudo)
            elif command -v doas >/dev/null; then
                AS_ROOT=(doas)
            else
                die "sudo or doas is needed for this. You can also run the script as root."
            fi
        fi
    else
        if (( EUID == 0 )) && [[ -n ${SUDO_USER:-}${DOAS_USER:-} ]]; then
            die "run this without sudo to use your own home folder."
        fi
        TARGET_DIR=$LOCAL_DIR
    fi
}

run() {
    ${AS_ROOT[@]+"${AS_ROOT[@]}"} "$@"
}

exists() {
    [[ -e $1 || -L $1 ]]
}

install_themes() {
    use_scope "$1"
    local theme new
    for theme in "${ALL_THEMES[@]}"; do
        [[ -f $SOURCE_DIR/$theme/index.theme ]] ||
            die "$theme is missing. Run this script from the full Kaze folder."
        [[ ! $TARGET_DIR/$theme -ef $SOURCE_DIR/$theme ]] ||
            die "$TARGET_DIR/$theme is the copy you are installing from."
    done

    echo "Installing to $TARGET_DIR"
    run mkdir -p -- "$TARGET_DIR"
    for theme in "${ALL_THEMES[@]}"; do
        # Copy first and swap after, so a failed copy leaves the old one alone
        new="$TARGET_DIR/.$theme.new"
        run rm -rf -- "$new"
        run cp -RP -- "$SOURCE_DIR/$theme" "$new"
        run chmod -R u=rwX,go=rX -- "$new"
        run rm -rf -- "${TARGET_DIR:?}/$theme"
        run mv -- "$new" "$TARGET_DIR/$theme"
        echo "  Installed $theme"
    done

    echo
    echo "Done. Pick a Kaze theme in System Settings > Colors & Themes > Icons."
    echo "If some icons still look old, log out and back in."
}

uninstall_themes() {
    use_scope "$1"
    local theme found=0
    for theme in "${ALL_THEMES[@]}"; do
        exists "$TARGET_DIR/$theme" || continue
        (( found )) || echo "Uninstalling from $TARGET_DIR"
        found=1
        run rm -rf -- "${TARGET_DIR:?}/$theme"
        echo "  Removed $theme"
    done

    # Don't leave Dolphin pointing at a theme that is gone
    if (( EUID != 0 )); then
        theme=$(dolphin_theme)
        [[ $theme != Kaze-*-sidebar ]] || is_installed "$theme" || reset_dolphin_theme
    fi

    if (( found )); then
        echo
        echo "Done. If you were using Kaze, pick another icon theme in System Settings."
    else
        echo "Kaze is not installed in $TARGET_DIR, nothing to remove."
    fi
}

is_installed() {
    local dir
    for dir in "$LOCAL_DIR" "$SYSTEM_DIR" /usr/share/icons; do
        [[ ! -f $dir/$1/index.theme ]] || return 0
    done
    return 1
}

# The icon theme set for Dolphin alone, if any
dolphin_theme() {
    command -v kreadconfig6 >/dev/null || return 0
    kreadconfig6 --file dolphinrc --group Icons --key Theme
}

reset_dolphin_theme() {
    kwriteconfig6 --file dolphinrc --group Icons --key Theme --delete
}

# The sidebar and the file view ask for the same icon names, so the theme can
# only make the usual folders monochrome, and only by size. The -symbolic names
# are always monochrome, so use those in the sidebar's own list of places.
# Drives aren't in that list, and the tray asks for the same names. So Dolphin
# gets its own theme, which only replaces the drives.
sidebar_icons() {
    local places="${XDG_DATA_HOME:-${HOME:?HOME is not set}/.local/share}/user-places.xbel"
    local icon name theme script=()
    (( EUID != 0 )) || die "run this as your own user, without sudo."
    [[ -f $places ]] || die "$places not found. Open Dolphin once, then try again."
    command -v kwriteconfig6 >/dev/null && command -v kreadconfig6 >/dev/null ||
        die "kreadconfig6 and kwriteconfig6 are needed for this. They come with KDE Plasma 6."

    if [[ $1 == undo ]]; then
        [[ $(dolphin_theme) != Kaze-*-sidebar ]] || reset_dolphin_theme
    else
        theme=$(kreadconfig6 --file kdeglobals --group Icons --key Theme)
        [[ " ${THEMES[*]} " == *" $theme "* ]] ||
            die "pick a Kaze theme in System Settings first, then try again."
        is_installed "$theme-sidebar" ||
            die "$theme-sidebar is not installed. Install Kaze again, then try again."
        kwriteconfig6 --file dolphinrc --group Icons --key Theme "$theme-sidebar"
    fi

    for icon in "$SOURCE_DIR"/Kaze-dark/24x24/places/*-symbolic.svg; do
        name=$(basename -- "$icon" -symbolic.svg)
        if [[ $1 == undo ]]; then
            script+=(-e "s|<bookmark:icon name=\"$name-symbolic\"/>|<bookmark:icon name=\"$name\"/>|")
        else
            script+=(-e "s|<bookmark:icon name=\"$name\"/>|<bookmark:icon name=\"$name-symbolic\"/>|")
        fi
    done

    cp -p -- "$places" "$places.kaze-backup"
    sed -i "${script[@]}" -- "$places"
    echo "Done. Close and reopen Dolphin to see the change."
    [[ $1 == undo ]] || echo "If you switch to another icon theme later, run this again or undo it."
    echo "The previous list was saved to $places.kaze-backup"
}

status() {
    local theme
    for theme in "${THEMES[@]}"; do
        if exists "$1/$theme"; then
            echo "installed"
            return
        fi
    done
    echo "not installed"
}

menu() {
    local choice
    cat <<EOF
Kaze icon theme

  Current user: $(status "$LOCAL_DIR")
  All users:    $(status "$SYSTEM_DIR")

  1) Install for me only
  2) Install for all users
  3) Uninstall for me only
  4) Uninstall for all users
  5) Also make drives and your own folders monochrome in Dolphin's sidebar
  6) Undo option 5
  q) Quit

EOF
    while true; do
        read -r -p "Choose an option: " choice || { echo; exit 0; }
        case $choice in
            1) install_themes local; return ;;
            2) install_themes system; return ;;
            3) uninstall_themes local; return ;;
            4) uninstall_themes system; return ;;
            5) sidebar_icons symbolic; return ;;
            6) sidebar_icons undo; return ;;
            q|Q) return ;;
            *) echo "Please enter a number from 1 to 6, or q." ;;
        esac
    done
}

case "$*" in
    "") menu ;;
    install) install_themes local ;;
    "install --system") install_themes system ;;
    uninstall) uninstall_themes local ;;
    "uninstall --system") uninstall_themes system ;;
    sidebar) sidebar_icons symbolic ;;
    "sidebar --undo") sidebar_icons undo ;;
    -h|--help) usage ;;
    *) usage >&2; exit 2 ;;
esac
