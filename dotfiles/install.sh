#!/bin/sh
set -eu

ROOT="$(cd "$(dirname "$0")" && pwd)"
MODE="${1:-full}"
OS_NAME="$(uname -s)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
# shellcheck source=SCRIPTDIR/manifest.sh
. "$ROOT/manifest.sh"

backup() {
    mv "$1" "${1}.bak.$(date +%Y%m%d%H%M%S)"
}

link_file() {
    src="$1"
    dest="$2"

    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        backup "$dest"
    fi
    mkdir -p "$(dirname "$dest")"
    ln -sfn "$src" "$dest"
}

include_gitconfig() {
    src="$1"
    dest="$2"

    # Older installs symlinked ~/.gitconfig into the repository.
    if [ -L "$dest" ]; then
        case "$(readlink "$dest")" in
            "$ROOT"/*) rm "$dest" ;;
            *) backup "$dest" ;;
        esac
    fi
    if [ -f "$dest" ] && grep -qF "path = $src" "$dest"; then
        return
    fi

    # Include first so settings already in (or later written to) the local
    # file override the shared defaults.
    tmp="$(mktemp "${dest}.XXXXXX")"
    printf '[include]\n    path = %s\n' "$src" > "$tmp"
    if [ -f "$dest" ]; then
        cat "$dest" >> "$tmp"
        backup "$dest"
    fi
    mv "$tmp" "$dest"
}

seed_gitconfig_local() {
    if [ ! -f "$HOME/.gitconfig.local" ] && [ -f "$ROOT/git/gitconfig.local.example" ]; then
        cp "$ROOT/git/gitconfig.local.example" "$HOME/.gitconfig.local"
    fi
}

prepare_local_bin() {
    local_bin="$HOME/.local/bin"

    # Older installs linked this entire directory into the repository. Move
    # externally generated tools out before replacing that link.
    if [ -L "$local_bin" ] && [ "$(readlink "$local_bin")" = "$ROOT/bin" ]; then
        migration_dir="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-bin.XXXXXX")"
        for entry in "$ROOT/bin"/*; do
            [ -e "$entry" ] || [ -L "$entry" ] || continue
            name="${entry##*/}"
            case " $BIN_NAMES " in
                *" $name "*)
                    ;;
                *)
                    mv "$entry" "$migration_dir/$name"
                    ;;
            esac
        done
        rm "$local_bin"
        mkdir -p "$local_bin"
        for entry in "$migration_dir"/*; do
            [ -e "$entry" ] || [ -L "$entry" ] || continue
            mv "$entry" "$local_bin/"
        done
        rmdir "$migration_dir"
    else
        mkdir -p "$local_bin"
    fi
}

entry() {
    in_scopes "$1" "$SCOPES" || return 0
    case "$2" in
        link) link_file "$ROOT/$3" "$4" ;;
        gitinclude) include_gitconfig "$ROOT/$3" "$4" ;;
    esac
}

if ! SCOPES="$(manifest_scopes "$MODE")"; then
    echo "Unknown mode: $MODE" >&2
    echo "Usage: $0 [full|minimal|linux|macos]" >&2
    exit 1
fi

prepare_local_bin
mkdir -p "$CONFIG_HOME/zsh/local"
manifest_entries
seed_gitconfig_local

if in_scopes full "$SCOPES" && command -v lesskey >/dev/null 2>&1; then
    lesskey
fi

printf "Dotfiles installed (%s on %s)\n" "$MODE" "$OS_NAME"
