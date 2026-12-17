# Dotfiles manifest, sourced by install.sh, verify.sh, and uninstall.sh.
# Each consumer defines `entry <scope> <kind> <source> <target>`, then calls
# `manifest_entries`.
#   scope: common (every mode) | full (every mode except minimal)
#   kind:  link       -> symlink target to source
#          gitinclude -> target is a local file that [include]s source, so
#                        `git config --global` never writes into this repo
# shellcheck shell=sh disable=SC2034
BIN_NAMES="git-fancy-log git-graph git-logall git-st"

manifest_entries() {
    entry common gitinclude git/gitconfig "$HOME/.gitconfig"
    entry common link git/ignore "$HOME/.config/git/ignore"
    entry common link zsh/zshrc "$HOME/.zshrc"
    entry common link zshenv "$HOME/.zshenv"
    entry common link zsh/conf.d "$CONFIG_HOME/zsh/conf.d"
    entry common link vim/vimrc "$HOME/.vimrc"
    entry common link vim/colors "$HOME/.vim/colors"
    for name in $BIN_NAMES; do
        entry common link "bin/$name" "$HOME/.local/bin/$name"
    done
    entry common link shellcheckrc "$HOME/.shellcheckrc"
    entry common link inputrc "$HOME/.inputrc"
    entry common link editorconfig "$HOME/.editorconfig"

    entry full link tmux/tmux.conf "$HOME/.tmux.conf"
    entry full link nvim/init.lua "$CONFIG_HOME/nvim/init.lua"
    entry full link nvim/lua "$CONFIG_HOME/nvim/lua"
    entry full link starship/starship.toml "$CONFIG_HOME/starship.toml"
    entry full link starship/starship.vm.toml "$CONFIG_HOME/starship.vm.toml"
    entry full link ghostty/config.ghostty "$CONFIG_HOME/ghostty/config.ghostty"
    entry full link aliases "$CONFIG_HOME/aliases"
    entry full link btop/btop.conf "$CONFIG_HOME/btop/btop.conf"
    entry full link bat/config "$CONFIG_HOME/bat/config"
    entry full link rg/rg.conf "$CONFIG_HOME/rg/rg.conf"
    entry full link fd/ignore "$CONFIG_HOME/fd/ignore"
    entry full link less/lesskey "$CONFIG_HOME/less/lesskey"
    entry full link less/lesskey "$HOME/.lesskey"
    entry full link opencode/cli.json "$CONFIG_HOME/opencode/cli.json"
    entry full link opencode/AGENTS.md "$CONFIG_HOME/opencode/AGENTS.md"
    entry full link opencode/themes/monokai-vibrant.json "$CONFIG_HOME/opencode/themes/monokai-vibrant.json"
    entry full link opencode/plugins/code-block-bg/tui.ts "$CONFIG_HOME/opencode/plugins/code-block-bg/tui.ts"
    entry full link opencode/plugins/tab-bar-style/tui.ts "$CONFIG_HOME/opencode/plugins/tab-bar-style/tui.ts"
}

# Prints the scopes a mode installs; fails on unknown modes.
manifest_scopes() {
    case "$1" in
        minimal) echo "common" ;;
        full|linux|macos) echo "common full" ;;
        *) return 1 ;;
    esac
}

in_scopes() {
    case " $2 " in
        *" $1 "*) return 0 ;;
    esac
    return 1
}
