#!/bin/sh
set -eu

ROOT="$(cd "$(dirname "$0")" && pwd)"
MODE="${1:-full}"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
# shellcheck source=SCRIPTDIR/manifest.sh
. "$ROOT/manifest.sh"

failures=0

color() {
    code="$1"
    shift
    printf "\033[%sm%s\033[0m\n" "$code" "$*"
}

entry() {
    in_scopes "$1" "$SCOPES" || return 0
    src="$ROOT/$3"
    dest="$4"

    case "$2" in
        link)
            if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
                color "1;32" "✅  $dest → $src"
                return
            fi
            ;;
        gitinclude)
            if [ -f "$dest" ] && [ ! -L "$dest" ] && grep -qF "path = $src" "$dest"; then
                color "1;32" "✅  $dest includes $src"
                return
            fi
            ;;
    esac
    color "1;31" "❌  $dest (missing)"
    failures=$((failures + 1))
}

if ! SCOPES="$(manifest_scopes "$MODE")"; then
    echo "Usage: $0 [full|minimal|linux|macos]" >&2
    exit 1
fi

color "1;36" "✨ Dotfiles link check ($MODE) ✨"
manifest_entries
[ "$failures" -eq 0 ]
