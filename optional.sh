#!/usr/bin/env bash
#
# Installs or uninstalls the Kaze icon themes.
# Run it without arguments for a menu, or see ./optional.sh --help

set -euo pipefail

THEMES=(Kaze-dark Kaze-light Kaze-twilight)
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
    for theme in "${THEMES[@]}"; do
        [[ -f $SOURCE_DIR/$theme/index.theme ]] ||
            die "$theme is missing. Run this script from the full Kaze folder."
        [[ ! $TARGET_DIR/$theme -ef $SOURCE_DIR/$theme ]] ||
            die "$TARGET_DIR/$theme is the copy you are installing from."
    done

    echo "Installing to $TARGET_DIR"
    run mkdir -p -- "$TARGET_DIR"
    for theme in "${THEMES[@]}"; do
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
    for theme in "${THEMES[@]}"; do
        exists "$TARGET_DIR/$theme" || continue
        (( found )) || echo "Uninstalling from $TARGET_DIR"
        found=1
        run rm -rf -- "${TARGET_DIR:?}/$theme"
        echo "  Removed $theme"
    done

    if (( found )); then
        echo
        echo "Done. If you were using Kaze, pick another icon theme in System Settings."
    else
        echo "Kaze is not installed in $TARGET_DIR, nothing to remove."
    fi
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
  q) Quit

EOF
    while true; do
        read -r -p "Choose an option: " choice || { echo; exit 0; }
        case $choice in
            1) install_themes local; return ;;
            2) install_themes system; return ;;
            3) uninstall_themes local; return ;;
            4) uninstall_themes system; return ;;
            q|Q) return ;;
            *) echo "Please enter 1, 2, 3, 4 or q." ;;
        esac
    done
}

case "$*" in
    "") menu ;;
    install) install_themes local ;;
    "install --system") install_themes system ;;
    uninstall) uninstall_themes local ;;
    "uninstall --system") uninstall_themes system ;;
    -h|--help) usage ;;
    *) usage >&2; exit 2 ;;
esac
