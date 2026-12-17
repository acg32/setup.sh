# Progress Log

## 2026-12-17 (repo cleanup)
- Removed unused 2024 Jekyll blog scaffold from `docs/` (`_config.yml`,
  `Gemfile*`, `index.markdown`, `about.markdown`, `404.html`, `_posts/`,
  `docs/.gitignore`) and dropped `testing_env/` + empty `.cursor/`.
- Set `save_config_on_exit = false` in `dotfiles/btop/btop.conf` so older btop
  versions stop rewriting the symlinked tracked config on exit.
- Tightened `.gitignore` (added `__pycache__/`, `*.pyc`, `nvim.log`, `.DS_Store`;
  dropped `.vagrant/`).
- Bumped `.github/workflows/ci.yml` actions to `actions/checkout@v7` and
  `actions/setup-python@v7` (eliminating Node 20 deprecation warnings) and added
  Python (`scripts/setup.py`, `scripts/share`) and OpenCode JSON syntax checks.
- Migrated remaining deprecated `ansible.builtin.apt_repository` tasks
  (`dev-tools` NodeSource repo → `deb822_repository` + cache refresh; `battery`
  legacy TLP PPA removal → `ansible.builtin.file`) and dropped dead commented
  Docker snippet in `battery/tasks/main.yaml`.
- Indexed `progress.md` and `learnings.md` in `docs/README.md` and backfilled
  `scripts/share` + Neovim 0.13 into `docs/CHANGELOG.md`.
- Verified locally: zero warnings on `ansible-playbook --syntax-check` across all
  6 playbooks, `python3 -m py_compile`, JSON checks, `zsh -n`, and `sh -n`.

## 2026-12-17 (OpenCode dotfiles setup)
- Added portable OpenCode V2 configuration under `dotfiles/opencode/`:
  `cli.json` (`monokai-vibrant` dark theme), `themes/monokai-vibrant.json`,
  `plugins/code-block-bg/tui.ts`, `plugins/tab-bar-style/tui.ts`, and global
  `AGENTS.md`.
- Registered all five paths as file-level `full`-scope symlinks in
  `dotfiles/manifest.sh` (keeping `opencode.json` providers/models/MCPs,
  `service.json`, credentials, and `skills/` machine-local and out of the public
  repo).
- Replaced the OpenCode installer's hard-coded PATH append in `dotfiles/zsh/zshrc`
  with a portable `[[ -d "$HOME/.opencode/bin" ]]` guard in
  `dotfiles/zsh/conf.d/80-toolchain.zsh`.
- Linked and verified on this host (`dotfiles/install.sh full`, `dotfiles/verify.sh full`),
  plus `zsh -n`, `sh -n`, JSON validation, `ansible-playbook --syntax-check`,
  and dotfiles round-trip in a temp `HOME` (`shellcheck` not installed locally;
  runs in CI on push).

## 2026-12-15 (Neovim 0.13 + config fixes)
- Upgraded Neovim from `0.12.4` to `0.13.0` on this host (`/opt/nvim-0.13.0`,
  linked into `/usr/local/bin/nvim` and `~/.local/bin/nvim`) and bumped
  `neovim_version` in `ansible/roles/dev-tools/defaults/main.yaml`.
- Fixed silent plugin breakages in `dotfiles/nvim/`:
  - Migrated `nvim-treesitter` from the removed `nvim-treesitter.configs` API to
    the `main`-branch API (`lazy = false`, `vim.treesitter.start()` on `FileType`),
    and added `mason-tool-installer.nvim` (`tree-sitter-cli`, `stylua`, `ruff`,
    `shfmt`, `prettier`) so parsers and `conform.nvim` formatters are installed.
  - Added lazy triggers for `lualine.nvim` (`VeryLazy`) and `gitsigns.nvim`
    (`BufReadPre`/`BufNewFile`, with hunk keymaps), and dropped `Comment.nvim`
    in favour of built-in `gc`/`gcc`.
  - Fixed `TrimTrailingWhitespace` to guard `modifiable`/`readonly`/`buftype`,
    skip `markdown`/`diff`, and preserve cursor + search register.
  - Added built-in OSC 52 clipboard fallback over SSH (`options.lua`) and
    enabled `set-clipboard on` + `allow-passthrough on` in `dotfiles/tmux/tmux.conf`.
  - Cleaned up deprecations (`vim.loop` → `vim.uv`, dropped deprecated `[d`/`]d`,
    stopped shadowing built-in `gr*` LSP defaults), moved LSP keymaps to
    `LspAttach`, added `ruff` LSP, wired `nvim-cmp` cmdline + `nvim-autopairs` +
    LuaSnip `<Tab>`, scoped homepage `rg --files` to git repos, and added
    `telescope-fzf-native.nvim`, `flash.nvim`, `mini.surround`, and `which-key`
    group labels.
  - Replaced `pyright` with Astral's `ty` LSP (via Mason, with `pyright` excluded
    from `mason-lspconfig` auto-enable) alongside `ruff`, added
    `ruff_organize_imports` before `ruff_format` in `conform.nvim`, and mapped
    `.run`/`.arch` config files to `python`.
- Verified locally: `nvim --version` (`v0.13.0`), ~37ms headless startup,
  Treesitter highlighting + LSP (`lua_ls`, `ty`, `ruff`) active, `textDocument/definition`
  resolving `.venv`, editable packages, and multi-venv workspaces, `.run` files
  getting `python` filetype + Treesitter + `ty`/`ruff`, and `:checkhealth` clean
  across `conform`, `nvim-treesitter`, `telescope`, and `which-key`. Not verified:
  interactive TTY rendering / Ghostty OSC 52 copy-paste end-to-end.

## 2026-11-18
- Added a Tailscale-served share on the cloud dev VM: one root, one folder per project, auto-generated index page.
  `scripts/share` (installed as `~/bin/share` on the VM) manages projects, live apps (own HTTPS port) and the index;
  `publish <project> <file|dir>...` (`dotfiles/zsh/conf.d/65-share.zsh`) rsyncs from the laptop and prints the URLs.
  Per-machine `SHARE_VM` (ssh alias) lives in `~/.config/zsh/local/share.zsh`, outside the repo.
- Registered the trainjob dashboard (:8765 -> https :8443) and the PR tracker (:8790 -> https :10000) as live apps.
- Fixed stale `/home/...` paths and the linux-amd64 binary in the opencode MCP config copied from the Linux VM.
- Apps now mount at `/<name>/` by default (`share app add NAME PORT`); `--own-port` keeps the dedicated 8443/10000 HTTPS port
  for apps with absolute asset paths (trainjob). PR tracker moved to `/pr-tracker/` after making its `fetch` calls relative; no restart needed.
- Not verified: behaviour after a VM reboot (relies on `tailscale serve --bg` persistence and the tmux sessions).

## 2026-10-16 (fixes)
- Moved the work-only `cpu-quotas` helper to `~/.config/zsh/local/60-cpu-quotas.zsh`;
  reverted `60-qol.zsh`.
- Gitconfig: removed work `[user]` + `credential.helper=store`; delta-optional
  pager; no hard-coded editor; `~/.gitconfig` is now an include stub (migrated
  on this VM); deleted `setup.py::ensure_git_pagers`.
- Added `dotfiles/manifest.sh` consumed by install/verify/uninstall.
- Ansible correctness: apt refresh after new repos, docker `user`, arch maps,
  pinned Neovim 0.12.4 in `/opt/nvim-<ver>`, idempotent prime/i386/cctk,
  GNOME ordering/universe/DBUS, NVIDIA Container Toolkit.
- CI was red on main (shellcheck in aliases/tmux); fixed and widened checks.
- Verified locally: shellcheck 0.9.0 clean, `zsh -n`, all playbook syntax
  checks, dotfiles round-trip in temp HOMEs, pager fallback in a PTY, new Jinja
  expressions via a non-become play. Not run: any playbook against a real host.

## 2026-10-16
- Full-repo audit (no code changes). Verified: all playbooks pass
  `--syntax-check`, all zsh files pass `zsh -n`, warm shell start ≈ 52ms,
  missing pager is fatal for interactive git. Flagged uncommitted work-only
  content (identity, `credential.helper=store`, Kueue helper) in a public repo.

## 2026-07-23 (later)
- Forwarded bash aliases into zsh: the `exec zsh` handoff inherits only exported
  env, so aliases tooling appends to `~/.bashrc` (e.g. `kjobs`) were dropped.
  `90-local.zsh` now runs `bash -ic 'alias -p'` (piped stdout keeps the `[ -t 1 ]`
  handoff guard from re-firing), caches it under `~/.cache/zsh/` keyed on
  `~/.bashrc`/`~/.bash_aliases` mtime, and sources it before repo/user aliases.
  Gated on the handoff marker so it only runs on bash→zsh VMs.
- Cleaned auto-installer pollution of tracked dotfiles: dropped the appended
  `alias kjobs`/`export PATH` from `dotfiles/zsh/zshrc` and the
  `url.insteadOf` rewrite from `dotfiles/git/gitconfig`; moved the rewrite into
  `~/.gitconfig.local` (already `[include]`d) where machine-local git config belongs.
## 2026-07-23
- Added a Zsh terminfo guard: fall back to `xterm-256color` when the current
  `$TERM` has no terminfo entry, fixing duplicated input under Ghostty (whose
  `xterm-ghostty` entry is absent on the VM) once highlighting was enabled.
- Bound Ghostty's standard Forward Delete sequence (`^[[3~`) to Zsh's
  `delete-char` widget.
- Enabled Starship's Kubernetes module for both local and VM shells.
- Fixed Homebrew Zsh plugin loading to use local `opt/<formula>` paths rather than formula-specific `brew --prefix` lookups, which can fail when Homebrew cannot refresh its API.
- Moved syntax highlighting to the final Zsh config file so its ZLE hooks are registered after Starship and local overrides.
- Corrected the syntax-highlighting guard: history-substring-search defines an unrelated `_zsh_highlight` function.
- Added `~/.config/zsh/local/` for machine-specific Zsh snippets and credentials outside the dotfiles repository.

- Seeded bash→zsh handoff for Google OS Login (login shell stays bash; `chsh`
  cannot change NSS users).
- Allowed Debian 12+ (and Ubuntu 24+) on the `vm` profile; Docker repo URI
  follows `ansible_distribution`. Pinned local inventory to `/usr/bin/python3`.
- Made Ansible become prompting conditional: skip `--ask-become-pass` when
  `sudo -n` succeeds (typical GCP/cloud VMs); override with `ASK_BECOME=0|1`.
- Added Ubuntu VM setup path: `playbook-vm.yaml`, Makefile `ansible-vm`, and
  setup profile `vm` (system-base + CLI/dev-tools; skips vscode, Chrome, zram,
  UFW, Docker, and Node/npm).
- Added `starship.vm.toml` (gruvbox_dark palette + always-on hostname) and seed
  `STARSHIP_CONFIG` into `~/.zshenv.local` for the vm profile (zshenv loads
  before `40-prompt.zsh`; `~/.zshrc.local` would be too late).
- Installed Starship via GitHub release in Ansible `dev-tools` so Ubuntu prompt
  init stops silently no-oping when only the config was linked.
- Softened preflight non-laptop chassis messaging when `setup_target=vm`.

## 2026-07-22
- Assessed missing live command-line highlighting on this macOS laptop.
- Confirmed root cause: `30-plugins.zsh` gates highlighting on Oh My Zsh, but OMZ is not installed and Brewfiles do not ship `zsh-syntax-highlighting` / `zsh-autosuggestions`.
- Added Homebrew formulas and direct, optional loading so the plugins work with or without Oh My Zsh.
- Added fzf-tab completion and zsh substring history search to the macOS profile and interactive config.
- Reworked bin installation to link only the four tracked Git helpers and migrated uv/Cursor-generated tools out of the repository.

## 2026-07-16
- Added Homebrew manifests matching the active base, UX, workloads, and personal setup profiles.
- Routed bootstrap, package targets, and dotfiles by operating system while preserving the Ubuntu Ansible path.
- Added Homebrew fzf shell integration and documented intentional macOS package differences.
- Added Starship to the macOS UX manifest so the linked prompt configuration is activated.
- Added Zsh prefix-history search bindings for the up and down arrow keys.
- Added a managed Ghostty configuration using AdwaitaMono Nerd Font and pragmatic macOS defaults.

## 2026-05-06
- Investigated `apt update` warnings from local apt sources.
- Identified duplicate Docker repository declarations in both `docker.list` and `docker.sources`.
- Updated the Docker role to remove the legacy `docker.list` file before managing the deb822 source.
- Updated the dev-tools role to replace the unpinned NodeSource source with an `amd64`-pinned entry for machines with `i386` enabled.

## 2026-02-08
- Fixed `make report` by restoring execute permissions on `scripts/system_report.sh`.
- Removed redundant `~/.local/bin` insertion from `dotfiles/zsh/conf.d/00-core.zsh` to avoid PATH duplication.
- Made CUDA library path handling idempotent in `dotfiles/zsh/conf.d/80-toolchain.zsh` using Zsh unique array semantics for `LD_LIBRARY_PATH`.
- Verified with a fresh report run that `make report` executes correctly.
- Upgraded `scripts/setup.py` into a clearer guided wizard while staying Python-native (`questionary + rich`).
- Added profile metadata (description, targets, ETA, recommended flag) and rendered a pre-selection profile guide table.
- Improved execution UX with numbered plan output, selected-profile summary, ETA hint, per-step runtime, and total runtime in final success panel.
- Kept CLI compatibility for existing automation flags (`--profile`, `--dotfiles`, `--yes`, `--dry-run`).
- Added custom `questionary` color styling to make interactive selection/confirmation prompts more expressive.
- Styled prompt UI elements (qmark, question, pointer, highlighted item, selected marker, answer, instruction, disabled text).
