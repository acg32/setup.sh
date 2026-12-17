# Forward aliases defined in bash's startup files into zsh.
#
# On OS Login VMs the login shell is bash, which hands off to zsh via
# `exec zsh` in ~/.bashrc. `exec` inherits exported env but drops shell-local
# aliases, so aliases that tooling appends to ~/.bashrc (e.g. `kjobs`) vanish
# once zsh takes over. Ask bash for its alias list (valid zsh syntax) and
# source it. Sourced before the repo/user aliases below so those can override.
_zsh_forward_bash_aliases() {
    has bash || return
    local bashrc="$HOME/.bashrc"
    # Only on hosts that actually hand off bash -> zsh; elsewhere a login
    # shell's unrelated bash aliases should not leak into zsh.
    { [[ -r "$bashrc" ]] && grep -q "setup.sh vm profile: zsh handoff" "$bashrc"; } || return

    local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
    local cache="$cache_dir/bash-aliases.zsh"
    local rc stale=0
    for rc in "$bashrc" "$HOME/.bash_aliases"; do
        [[ -f "$rc" && "$rc" -nt "$cache" ]] && stale=1
    done
    if [[ ! -f "$cache" || $stale -eq 1 ]]; then
        mkdir -p "$cache_dir"
        # Piped stdout is not a TTY, so ~/.bashrc's `[ -t 1 ]` handoff guard
        # stays false and this bash does not re-exec into zsh.
        bash -ic 'alias -p' 2>/dev/null >| "$cache"
    fi
    safe_source "$cache"
}
_zsh_forward_bash_aliases
unfunction _zsh_forward_bash_aliases

# Aliases and per-machine overrides
if [[ -f "$HOME/.config/aliases/common.sh" ]]; then
    safe_source "$HOME/.config/aliases/common.sh"
fi

if [[ -f "$HOME/.zshrc.local" ]]; then
    safe_source "$HOME/.zshrc.local"
fi

# Per-machine configuration and credentials live outside this repository.
local_conf_dir="${XDG_CONFIG_HOME:-$HOME/.config}/zsh/local"
for file in "$local_conf_dir"/*.zsh(N); do
    safe_source "$file"
done
