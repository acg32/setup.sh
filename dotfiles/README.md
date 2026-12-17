# Dotfiles (portable user layer)

These files are meant to work on Ubuntu 24+, macOS, and SSH servers.
Nothing here requires root or a specific OS.

## Install
```bash
make install
```

## Minimal install (SSH-safe)
```bash
make minimal
```

## Verify or uninstall
```bash
make verify            # full install; use MODE=minimal after `make minimal`
make uninstall
```

Every managed path is listed once in `manifest.sh`; `install.sh`, `verify.sh`,
and `uninstall.sh` all read it.

## Notes
- `~/.gitconfig` is a small local file that `[include]`s `git/gitconfig`, not
  a symlink, so `git config --global` (and tools that call it) write to the
  local file instead of this public repository.
- Git uses delta as pager when installed and falls back to `less`; the editor
  follows `$EDITOR` (set by zsh to nvim or vim when present).
- Machine-wide Git identity and other private settings live in
  `~/.gitconfig.local` (auto-seeded on first install).
- Work repositories under `~/work/` can override those settings with
  `~/.gitconfig.work`:
  ```bash
  cp git/gitconfig.work.example ~/.gitconfig.work
  $EDITOR ~/.gitconfig.work
  ```
  Change `gitdir:~/work/` in `git/gitconfig` if work repositories live
  elsewhere. Git's `gitdir` match includes repositories in subdirectories.
- Optional tools (starship, oh-my-zsh, fzf, delta, ripgrep, fd, bat, eza, jq) are used when present.
- Starship links both `starship.toml` (laptop `aci`) and `starship.vm.toml`
  (gruvbox_dark + hostname). The `vm` setup profile seeds `STARSHIP_CONFIG` in
  `~/.zshenv.local` (must be set before prompt init; `~/.zshrc.local` loads too late).
- Existing dotfiles are backed up with a `.bak.<timestamp>` suffix before linking.
- Vim users get `~/.vimrc` + `~/.vim/colors` with a built-in colorscheme.
- Optional aliases live in `~/.config/aliases/`.
- Global ignore file is linked to `~/.config/git/ignore`.
- Readline defaults are linked to `~/.inputrc`.
- Tool defaults are linked under `~/.config/` for Ghostty, OpenCode (TUI `cli.json`, theme, TUI plugins, and global `AGENTS.md`), `rg`, `fd`, `bat`, and `less`.
- OpenCode's `opencode.json` (providers/model settings, MCP servers), `service.json`, credentials, and `skills/` are intentionally left unmanaged and machine-local so private/work settings stay out of Git.
- Ghostty uses the installed `AdwaitaMono Nerd Font` family.
- Optional per-machine overrides:
  - `~/.vimrc.local`
  - `~/.config/nvim/init.local.lua`
  - `~/.zshrc.local`
  - `~/.zshenv.local` (early; use for `STARSHIP_CONFIG` and PATH)
  - `~/.config/zsh/local/*.zsh` for machine-specific shell configuration and
    credentials (for example, `01-cohere.zsh`). This directory is deliberately
    outside the linked dotfiles tree and is never managed by Git.
