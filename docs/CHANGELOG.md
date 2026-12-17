# Changelog

## Unreleased
- Repo cleanup: removed unused 2024 Jekyll scaffold in `docs/` and `testing_env/`
  Vagrant rig; set `save_config_on_exit = false` in `dotfiles/btop/btop.conf`;
  ignored `__pycache__/`, `*.pyc`, `nvim.log`, and `.DS_Store`; bumped GitHub
  Actions to `@v7` with Python/JSON lint checks; migrated remaining deprecated
  `apt_repository` tasks (NodeSource, legacy TLP PPA) to `deb822_repository`/file
  cleanup.
- Added portable OpenCode dotfiles (`cli.json`, `monokai-vibrant` theme,
  `code-block-bg` and `tab-bar-style` TUI plugins, and global `AGENTS.md`) via
  file-level links in `dotfiles/manifest.sh`, leaving `opencode.json` (model
  providers/MCPs) and secrets unmanaged; added portable `~/.opencode/bin` PATH
  handling in `80-toolchain.zsh`.
- Upgraded Neovim to `0.13.0`: migrated `nvim-treesitter` to `main`-branch API,
  added `mason-tool-installer.nvim`, swapped `pyright` for `ty` + `ruff`, fixed
  silent `lazy.nvim` unloads, and enabled OSC 52 clipboard passthrough in Neovim
  and tmux.
- Added Tailscale-served VM project/app sharing (`scripts/share` + `publish` in
  `dotfiles/zsh/conf.d/65-share.zsh`, mounting live apps at `/<name>/` by default).
- `~/.gitconfig` is now a local include stub instead of a symlink, so global
  Git writes stay out of the repository; dropped a tracked work identity and
  plaintext `credential.helper=store`.
- Git no longer aborts when delta or nvim is missing (pager falls back to
  `less`, editor follows `$EDITOR`); removed the setup wizard's global pager writes.
- Single dotfiles manifest shared by install/verify/uninstall; `verify` honours
  the install mode and exits non-zero on failure.
- Ansible: refresh apt after adding deb822 repos (fresh-install failures for
  VS Code, Docker, Wine, RetroArch); Docker group targets `user`, not root;
  arch-aware Docker and Neovim; pinned, idempotent Neovim install; idempotent
  PRIME, i386, and Dell charge-threshold tasks; GNOME installs dconf before use,
  drops a duplicate universe source, and detects the session bus correctly.
- Docker installs the NVIDIA Container Toolkit and runtime when `nvidia.enable`.
- CI: check every playbook, zsh syntax, `bin/` helpers, and a dotfiles
  install/uninstall round-trip; fixed pre-existing shellcheck failures.
- Forwarded bash aliases into Zsh on bash→Zsh handoff VMs, so aliases tooling
  appends to `~/.bashrc` (e.g. `kjobs`) survive the `exec zsh` switch.
- Removed auto-installer edits from tracked dotfiles and routed machine-local
  Git URL rewrites to `~/.gitconfig.local`.
- Fell back to `xterm-256color` in Zsh when the terminal's own terminfo is
  missing (fixes duplicated input under Ghostty over SSH).
- Bound the standard terminal Forward Delete sequence in Zsh.
- Enabled the active Kubernetes context and namespace in the shared Starship prompt.
- Added an untracked per-machine Zsh configuration directory for credentials and local shell integrations.
- Fixed macOS Zsh plugin loading when Homebrew cannot reach its package API.
- Fixed Zsh syntax highlighting hook order after prompt and local configuration.
- Fixed a Zsh plugin function-name collision that prevented syntax highlighting from loading.
- Added an optional directory-scoped Git identity and config for repositories under `~/work/`.
- Changed dotfiles bin installation to link only repository-owned helpers and preserve externally installed tools in `~/.local/bin`.
- Seeded bash→zsh handoff in `~/.bashrc` for Google OS Login VMs (`chsh`
  cannot change the login shell).
- VM profile skips zram, UFW, Docker, and Node/npm (plus vscode/Chrome GUI bits).
- Skipped Google Chrome apt-source arch cleanup on `setup_target=vm`
  (no GUI browsers on headless VMs; Chrome was never installed by Ansible anyway).
- Extended `vm` profile to Debian 12+ (Docker repo follows distro); pin local Python interpreter.
- Made Ansible become prompting skip when passwordless sudo is available (`ASK_BECOME` override).
- Added Ubuntu `vm` setup profile and `playbook-vm.yaml` (tooling without laptop UX).
- Added Starship VM theme (`starship.vm.toml`) with gruvbox_dark palette and always-on hostname;
  `vm` profile seeds `STARSHIP_CONFIG` via `~/.zshenv.local`.
- Installed Starship from GitHub releases in the Ansible `dev-tools` role.
- Softened preflight chassis messaging when `setup_target=vm`.
- Added Homebrew fzf-tab completion and substring-based history search.
- Added Homebrew zsh autosuggestions and live syntax highlighting to the macOS UX profile.
- Added profile-matched Homebrew setup and platform-aware install routing for macOS.
- Split Ansible playbooks by intent (base, UX, workloads, personal).
- Consolidated dotfiles and added QoL defaults (rg/fd/bat/less/inputrc).
- GNOME terminal profile captured and applied via Ansible.
- Added root Makefile and dotfiles verify/uninstall helpers.
- Added preflight checks and playbook summaries for safer runs.
- Added interactive setup CLI and Makefile target.
- Added editorconfig and local override hooks.
- Cleaned VS Code repo setup and pinned repo architectures to avoid apt i386 warnings.
- Removed legacy TLP PPA on Noble and normalized Google Chrome repo arch to avoid apt warnings.
- Added systemd zram generator setup (default 24G, lz4).
- Switched Docker to socket-activated on-demand daemon.
- Set NVIDIA PRIME to on-demand by default via nvidia role.
- Enabled NVIDIA role in base playbook (opt-out via nvidia.enable).

## Commit styleguide

- Use a playful, fanciful tone and keep it short.
- Include emojis in the subject line.
- Format: "<emoji> <whimsical verb>: <what changed>".
- Keep the subject under 72 characters; add a body only if needed.
