# Learnings

## 2026-12-17 (OpenCode & cleanup)
- `btop`'s `save_config_on_exit = true` rewrites symlinked `dotfiles/btop/btop.conf`
  whenever any host with a different btop version exits; keep it `false`.
- `ansible.builtin.apt_repository` is deprecated (removal in `ansible-core 2.25`);
  use `ansible.builtin.deb822_repository` (+ conditional `apt: update_cache: true`)
  for repos and `ansible.builtin.file: state: absent` for legacy `.list`/`.sources`
  cleanup.
- OpenCode V2 splits terminal UI preferences (`~/.config/opencode/cli.json`,
  `themes/`, `plugins/`) from server/model/MCP config (`opencode.json`) and
  daemon auth (`service.json`). Never symlink the whole `~/.config/opencode`
  directory into a public dotfiles repo.
- Link OpenCode plugins at the file level (`plugins/<name>/tui.ts`), not the
  plugin directory: `install.sh` backs up existing targets as `<target>.bak.<ts>`,
  and OpenCode auto-discovers `<global-config>/plugins/*/tui.ts`, so a backed-up
  directory `plugins/<name>.bak.<ts>/tui.ts` would load as a duplicate plugin,
  whereas `tui.ts.bak.<ts>` is ignored.
- OpenCode's installer appends a hard-coded `export PATH=/home/<user>/.opencode/bin:$PATH`
  to `~/.zshrc` (which is a symlink into this repo). Handle `~/.opencode/bin`
  portably in `80-toolchain.zsh` instead and check `git diff` after upgrades.

## 2026-12-15 (Neovim)
- With `lazy.nvim` `defaults = { lazy = true }`, any plugin spec missing
  `lazy = false`, `event`, `cmd`, or `keys` (and not referenced as a dependency)
  will stay unloaded forever without warning (`lualine`, `gitsigns`, `Comment`
  were all silently dead).
- `nvim-treesitter` `main` branch is an incompatible rewrite: `nvim-treesitter.configs`
  was removed, lazy-loading is unsupported (`lazy = false`), highlighting is
  started per-buffer via `vim.treesitter.start()` in a `FileType` autocmd, and
  `tree-sitter-cli` (>= 0.26.1) is required — Mason ships it as `tree-sitter-cli`
  so `mason-tool-installer.nvim` keeps it portable alongside formatters.
- `safe_require` wrappers in plugin configs hide API breakages completely; always
  verify loaded plugins and `:checkhealth` after upgrades.
- On Neovim 0.13, `:checkhealth` runs asynchronously in headless mode; wait briefly
  before writing the health buffer in scripted checks.
- `mason-lspconfig` v2 enables all installed Mason LSPs by default
  (`automatic_enable = true`); when swapping `pyright` → `ty`, exclude `pyright`
  in `automatic_enable.exclude` (and uninstall it) so both servers don't attach
  together. `ty` auto-discovers per-directory `.venv`s and editable `.pth`
  installs (solving monorepos whose root `pyproject.toml` lacks `[tool.pyright] venv`).

## 2026-11-18
- `tailscale serve` of a *path* needs root even after `tailscale set --operator=$USER`; proxying a port does not. `scripts/share` retries with `sudo -n`.
- Tailscale Serve only allows HTTPS ports 443, 8443 and 10000, so at most two live apps next to the root share. Apps with absolute asset paths (`/static/...`) cannot be mounted under a sub-path.
- First HTTPS request to a fresh `*.ts.net` name can hang ~30s while the certificate is issued; retry before debugging.
- zsh: `"$vm:share/x"` is parsed as the `:s` history modifier ("bad substitution"). Write `"${vm}:share/x"`.
- `~/.zshrc` is a symlink into this repo: `sed -i` fails on it on macOS, and anything appended (e.g. installers adding PATH lines) lands in the repo as uncommitted changes.
- Non-interactive `ssh host cmd` does not have `~/bin` on PATH on the VM; call tools by full path.
- `tailscale serve --set-path=/x http://127.0.0.1:P` strips `/x` before proxying (backend sees `/`) and does not redirect `/x` to `/x/`. Apps must use relative URLs; derive the base from `location.pathname` (add a trailing `/` if missing).

## 2026-10-16 (repo audit)
- The repo is PUBLIC (`acg32/setup.sh`). Anything written into tracked files
  through the `~/.gitconfig` / `~/.zshrc` / btop symlinks is one commit away
  from publication. Recurring offenders: `git config --global` (incl. our own
  `setup.py::ensure_git_pagers` — tab-indented lines are its fingerprint),
  installers appending to rc files, btop `save_config_on_exit` (an older btop
  rewrites the file in its own format).
- Git with `core.pager`/`pager.*` set to a missing binary is FATAL in a TTY
  (`fatal: unable to execute pager 'delta'`), not a soft fallback. Piped output
  hides it, so test with `script -qc '...' /dev/null`.
- `[user]` after `[include]` in gitconfig wins over the include (last value
  wins), silently disabling `.gitconfig.local` and `includeIf` identities.
- With play-level `become: true`, facts (`ansible_user_id`, `ansible_env.*`)
  are gathered as root; use the explicit `user` var + `getent` as `dev-tools`
  does. `DBUS_SESSION_BUS_ADDRESS` is stripped by sudo.
- Sandbox: ansible needs `~/.ansible/tmp` (run unsandboxed); `script` needs a
  PTY (unsandboxed). Warm `zsh -i -c exit` ≈ 52ms on the GCP VM; compinit +
  compaudit ≈ 12ms of it — not worth optimizing.
- This VM's zsh plugins come from Linuxbrew installed out-of-band; the Ansible
  path installs no zsh plugins on Linux.
- Ansible `apt` `cache_valid_time` is purely time-based (checks the apt stamp
  mtime). `deb822_repository` does NOT refresh the cache (`apt_repository`
  does), so a repo added after `system-base` refreshed is never fetched. Always
  `register` the repo and run `apt: update_cache: true` when it changed.
- `git config --global --get` does not follow `[include]` (includes default
  off for a specific file); use plain `git config --get` to see effective values.
- `# shellcheck source=SCRIPTDIR/x.sh` resolves sourced files relative to the
  script (works on shellcheck 0.9.0, the CI version).
- CI on main had been red since the aliases/tmux scripts landed; check
  `gh run list` before trusting "CI passes".
## 2026-07-23
- `exec /usr/bin/zsh -l` in `~/.bashrc` inherits only *exported* env; bash
  aliases and functions are shell-local and die at exec. So auto-installer
  exports (secrets, PATH, tokens) reach zsh, but `alias kjobs=...` does not.
- Fighting installers by hand-migrating their `~/.bashrc` appends is a losing
  race — they re-append. Instead, forward: `bash -ic 'alias -p'` prints aliases
  in zsh-compatible syntax. Piped (non-TTY) stdout keeps `~/.bashrc`'s
  `[ -t 1 ]` handoff guard false, so the helper bash does not re-exec into zsh.
  Cost is ~35ms; cache it keyed on rc-file mtime (rebuilds exactly when tooling
  edits `~/.bashrc`).
- `local` is only valid inside a function in zsh; wrap top-level conf.d logic in
  a throwaway function (then `unfunction`) when you need locals.
- `~/.zshrc` and `~/.gitconfig` are symlinks into this repo, so any tool that
  writes to them pollutes tracked files. Keep machine-local git config in
  `~/.gitconfig.local` (already `[include]`d) and machine-local zsh in
  `~/.config/zsh/local/`.
- Duplicated typed characters ("ls" -> "llsls") after enabling
  zsh-syntax-highlighting = a terminfo mismatch, not a highlighting bug.
  Highlighting redraws the line each keystroke; if `$TERM` has no terminfo
  entry, ZLE miscomputes the cursor and duplicates input. Ghostty sets
  `TERM=xterm-ghostty`, which minimal servers lack. Fall back to
  `xterm-256color` when `infocmp "$TERM"` fails (guarded by `has infocmp`).
- Ghostty's standard Forward Delete sequence is `^[[3~`; Zsh leaves it
  unbound by default, so bind it explicitly to `delete-char`.
- Starship's Kubernetes module is disabled by default; enable it explicitly and add `$kubernetes` to the prompt format to show the active context.
- Because `~/.config/zsh/conf.d` is a symlink into the repository, machine-local Zsh snippets need a sibling directory such as `~/.config/zsh/local/`, not another file under `conf.d`.
- `zsh-history-substring-search` also defines `_zsh_highlight`; use `ZSH_HIGHLIGHT_VERSION` to detect the syntax-highlighting plugin rather than testing that function name.
- `zsh-syntax-highlighting` must be sourced after every other ZLE-using configuration, including prompt frameworks and local overrides; loading it earlier can leave its library present without live highlighting.
- Calling `brew --prefix <formula>` from an interactive shell can trigger Homebrew API refreshes and fail in restricted networks. Resolve the Homebrew root once, then use its stable `opt/<formula>` symlinks to source installed plugins without network access.

- Google OS Login users are not in `/etc/passwd`, so `chsh` fails. Login
  shell stays `/bin/bash`. Fix: seed `~/.bashrc` with an interactive
  `exec /usr/bin/zsh -l` handoff (vm profile via setup.py).
- Cloud VMs: skip zram, host UFW, Docker, and Node/npm unless needed; keep
  CLI tooling (rg/fd/bat/starship/nvim). GCP VPC/IAP already firewalls.
- This onboarding VM is Debian 13, not Ubuntu. Laptop playbooks stay
  Ubuntu-only; `setup_target=vm` preflight must accept Debian 12+ or the
  profile is unusable on GCP Debian images. Docker apt URIs must use
  `linux/debian` (not ubuntu) when `ansible_distribution` is Debian.
- `--ask-become-pass` is for the *sudo* password, not SSH. GCP/IAP VMs often
  have NOPASSWD sudo; prompting then is useless. Detect with `sudo -n true`
  and skip the flag (override via `ASK_BECOME`).
- Ubuntu Ansible never installed Starship; linking `starship.toml` alone left
  `40-prompt.zsh` as a silent no-op. Install the binary in `dev-tools` (same
  lesson as macOS Brewfile.ux).
- VM vs laptop prompt cue: keep one layout, switch via `STARSHIP_CONFIG` + a
  second toml (`palette` + `$hostname` with `ssh_only = false`). Seed
  `~/.zshenv.local` (sourced from `zshenv` before prompt init) — not
  `~/.zshrc.local`, which loads in `90-local.zsh` after Starship init.
  Ansible stays out of user taste.
- `playbook-vm.yaml` should set nested `nvidia.enable: false` under `vars`
  (dotted key literals do not override `config.yaml` maps).
- Preflight chassis warnings are laptop bias; for `setup_target=vm` treat
  non-laptop chassis as expected, not scary.

## 2026-07-22
- Live typing colors in zsh come from `zsh-syntax-highlighting` (not Starship, not Ghostty theme). Ghost history suggestions are `zsh-autosuggestions`.
- The original repo wiring exposed both only as Oh My Zsh plugins behind `[[ -d ~/.oh-my-zsh ]]`; direct optional loading now makes the Homebrew setup independent of OMZ.
- On macOS, prefer Homebrew formulas + direct `source` (no OMZ required): `zsh-syntax-highlighting`, `zsh-autosuggestions`. Caveat: syntax highlighting must be sourced near the end of interactive init.
- OMZ stock does not include `zsh-syntax-highlighting`, `zsh-autosuggestions`, or `fzf-tab`; those need `custom/plugins/` clones even when OMZ is present. Declaring them in `plugins=(...)` alone is not enough.
- Ubuntu Ansible (`system-base` / `dev-tools`) also does not install these plugins — same silent gap on Linux unless added manually.
- `fzf-tab` must load after `compinit`; substring history search must bind the arrow keys after the repo's default prefix-history widgets.
- Never symlink an entire dotfiles `bin` directory to `~/.local/bin`: installers such as uv and Cursor write there and pollute the repository. Link an explicit allowlist of repository-owned helpers instead.

## 2026-07-16
- Profile-scoped Brewfiles preserve the existing setup vocabulary without making Ubuntu-specific Ansible roles conditional and harder to reason about.
- Package parity should follow intent rather than names: macOS already provides certificates, OpenSSH, zsh, and compiler tooling, while zram, NVIDIA PRIME, TLP, UFW, and fwupd have no direct package-equivalent.
- Adding Homebrew's standard prefixes to the root Makefile PATH lets a freshly bootstrapped `uv` run in the same `make install` invocation.
- Homebrew's fzf formula exposes shell integration under its formula prefix, not Debian's `/usr/share/doc/fzf/examples` path.
- Homebrew renamed the Docker cask to `docker-desktop`; its general Wine casks are deprecated and scheduled for removal, so Wine is not a durable macOS package mapping.
- Linking Starship's configuration is insufficient on a fresh machine; the UX package profile must also install the `starship` executable or prompt initialization is skipped.
- Zsh does not read `.inputrc`; matching readline's prefix-history arrows requires explicit ZLE widgets and `bindkey` mappings.
- Ghostty supports the XDG path `~/.config/ghostty/config.ghostty` on macOS, which fits the existing portable dotfile layout and backup/link lifecycle.

## 2026-05-06
- Docker's deb822 source (`docker.sources`) and legacy one-line source (`docker.list`) describe the same apt targets, so leaving both creates duplicate target warnings for Packages, Translations, DEP-11, icons, and CNF metadata.
- This laptop has `i386` enabled as a foreign architecture, so third-party repositories that only publish `amd64` packages should be explicitly architecture-pinned to avoid apt acquisition notices.
- `apt-get indextargets` is useful without sudo for confirming which source file owns each apt target and for surfacing duplicate source warnings.

## 2026-02-08
- `make report` depends on direct execution (`./scripts/system_report.sh`), so the script mode bit is part of functional correctness, not just style.
- In this repo, `dotfiles/zshenv` already prepends `~/.local/bin`; doing it again in interactive config creates avoidable PATH churn.
- CUDA env setup is safer when handled via Zsh's tied arrays (`ld_library_path`/`LD_LIBRARY_PATH`) with `typeset -U` to prevent repeated entries.
- `questionary + rich` is already sufficient for a noticeably better setup UX when profile metadata is explicit and shown before prompting.
- Parsing profile key from display text is brittle; returning typed profile values directly from `questionary.Choice` is safer and simpler.
- Showing per-step and total runtime gives useful operator feedback during setup without adding heavy dependencies or framework complexity.
- `questionary` theming can be centralized with `prompt_toolkit` `Style.from_dict(...)`, then reused across `select` and `confirm` for a coherent visual identity.
- CLI dry-runs do not exercise interactive prompt styling; they still provide a safe behavior regression check for the non-interactive path.
