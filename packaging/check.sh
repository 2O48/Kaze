#!/usr/bin/env bash
# Checks an installed or removed package: check.sh installed|removed

set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

for theme in Kaze-{dark,light,twilight}{,-sidebar}; do
    target=/usr/share/icons/$theme
    case ${1:-} in
        installed)
            diff -r --no-dereference --exclude=icon-theme.cache "$theme" "$target"
            [[ -z $(find "$target" -xtype l) ]] || { echo "Broken links in $target"; exit 1; }
            [[ -z $(find "$target" ! -user root) ]] || { echo "Wrong owner in $target"; exit 1; }
            ;;
        removed) [[ ! -e $target ]] || { echo "$target was left behind"; exit 1; } ;;
        *) echo "Usage: check.sh installed|removed"; exit 2 ;;
    esac
    echo "$theme: $1"
done
