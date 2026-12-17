#!/bin/sh
set -eu

ROOT="$(cd "$(dirname "$0")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
# shellcheck source=SCRIPTDIR/manifest.sh
. "$ROOT/manifest.sh"

remove_link() {
    dest="$1"

    if [ -L "$dest" ]; then
        target="$(readlink "$dest")"
        case "$target" in
            "$ROOT"/*)
                rm -f "$dest"
                ;;
        esac
    fi
}

# Drop the [include] written by install.sh; keep any local settings.
remove_gitinclude() {
    src="$1"
    dest="$2"

    [ -f "$dest" ] && [ ! -L "$dest" ] || return 0
    grep -qF "path = $src" "$dest" || return 0

    tmp="$(mktemp "${dest}.XXXXXX")"
    awk -v want="path = $src" '
        { line = $0; sub(/^[ \t]+/, "", line) }
        held != "" { if (line != want) print held; held = "" }
        $0 == "[include]" { held = $0; next }
        line == want { next }
        { print }
        END { if (held != "") print held }
    ' "$dest" > "$tmp"
    if grep -q '[^[:space:]]' "$tmp"; then
        mv "$tmp" "$dest"
    else
        rm -f "$tmp" "$dest"
    fi
}

restore_backup() {
    dest="$1"
    # shellcheck disable=SC2012
    latest="$(ls -1d "${dest}".bak.* 2>/dev/null | tail -n 1 || true)"
    if [ -n "$latest" ] && [ ! -e "$dest" ]; then
        mv "$latest" "$dest"
    fi
}

entry() {
    case "$2" in
        link) remove_link "$4" ;;
        gitinclude) remove_gitinclude "$ROOT/$3" "$4" ;;
    esac
    restore_backup "$4"
}

lesskey_linked=false
if [ -L "$HOME/.lesskey" ]; then
    target="$(readlink "$HOME/.lesskey")"
    case "$target" in
        "$ROOT"/*)
            lesskey_linked=true
            ;;
    esac
fi

manifest_entries

if [ "$lesskey_linked" = true ] && [ -f "$HOME/.less" ]; then
    rm -f "$HOME/.less"
fi

printf "Dotfiles removed; backups restored when available.\n"
