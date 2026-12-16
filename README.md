# dotfiles

My dotfiles, managed with [chezmoi](https://www.chezmoi.io/).

## Bootstrap a new machine

On distros without a chezmoi package (e.g. Debian trixie), install the
binary first:

```sh
sudo sh -c 'curl -sfL https://get.chezmoi.io | sh -s -- -b /usr/local/bin'
# or, without sudo (~/.local/bin is in PATH via prezto):
curl -sfL https://get.chezmoi.io | sh -s -- -b "$HOME/.local/bin"
```

On Chimera Linux, chezmoi is packaged in the `user` repository, which is
not enabled by default:

```sh
doas apk add chimera-repo-user
doas apk update
doas apk add chezmoi git
```

On a new Mac, first add its `LocalHostName` (`scutil --get
LocalHostName`) as `desktop` to the profile map (see Profiles below) and
install the Xcode Command Line Tools, so `git` works for the clone:

```sh
xcode-select --install
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin" \
    init --apply https://github.com/rbgarga/dotfiles.git
```

The first apply installs Homebrew (asking for the sudo password) and
everything in `.Brewfile`, casks included.

1. Install chezmoi, then:

```sh
chezmoi init --apply git@github.com:rbgarga/dotfiles.git
```

chezmoi clones prezto (`rbgarga/prezto`) into `~/.zprezto` and links the
runcoms (`zshrc`, `zprofile`, `zpreztorc`, `zlogout`) into `$HOME`.
`~/.zshenv` and `~/.zlogin` are small files of this repo that source
prezto's ones: `.zshenv` first points `SSH_AUTH_SOCK` at the desktop
session's agent in shells outside the session (ssh logins), so prezto
does not start another one; `.zlogin` attaches ssh logins to tmux.

2. Open `nvim` once; `lazy.nvim` bootstraps itself and installs plugins.

## Profiles: desktop vs ssh

`.chezmoi.toml.tmpl` holds a central hostname → profile map
(`desktop` or `ssh`). Unknown hosts default to `ssh`, which gets the
minimal config. To add a machine, add its short hostname to the map
(on macOS the key is the Bonjour `LocalHostName`, not the DHCP-assigned
hostname, which changes with the network):

```go
{{- $profiles := dict
      "m2" "desktop"
      "buildbox" "ssh"
-}}
```

The map also holds a `$poudriere` list with the hosts running the
poudriere nginx frontend — only those get `/usr/local/etc/nginx/nginx.conf`.

**After editing the map, run `chezmoi init` once on the affected hosts** —
the config template only renders at init; `chezmoi update` alone will not
re-evaluate it.

`.chezmoiignore` uses the profile and OS to decide which files are
installed (e.g. Sway, Waybar, mako and fuzzel only on FreeBSD desktop
hosts, XCompose/login_conf only on FreeBSD).

**Omarchy** (`tp`): a desktop-profile host that also sets the `omarchy`
flag (the `$omarchy` list in `.chezmoi.toml.tmpl`), which enables
`~/.config/hypr` and `~/.config/omarchy`; other hosts drop a stray
`~/.config/omarchy/shell.json` stub on every apply. Omarchy's Hyprland config is Lua and loads
`~/.config/hypr/input.lua` after its defaults as the user's override file,
so that is the only file managed: keyboard layouts (us + us-intl,
ctrl+space toggle, caps/esc swap) and touchpad settings, ported from the
input section of the Sway config. Everything not set there keeps Omarchy's
default.

Other Omarchy adjustments (all gated on the `omarchy` flag unless noted):
`hypr/looknfeel.lua` removes the gaps between windows; `hypr/monitors.lua`
sets the monitor scale (1.0 on the 14" 1080p panel of `tp`);
`omarchy/modify_shell.json` is a `modify_` script (needs `jq`) that only
forces the bar to the top of the screen and leaves the rest of Omarchy's
`shell.json` alone; `.chezmoiremove` deletes the Omarchy files that override
the managed config (its `~/.config/tmux/tmux.conf`, which tmux loads after
`~/.tmux.conf`, and its nvim theme/transparency specs) and Omarchy's theme
menu puts them back, so re-run `chezmoi apply` after using it. The ghostty
config is a template: a smaller font on Linux and the macOS-only tweaks and
keybinds stay on the mac. Desktops install `ttf-meslo-nerd` for the font.

**FreeBSD desktop** (`e14`): Sway started by `ly` on ttyv1 (Alt-F2,
session "Sway (session)", which adds a D-Bus session bus for the portals
and mako), Waybar, fuzzel, mako, swaylock/swayidle, cliphist, ghostty and
Firefox, all in Gruvbox; the key bindings are in `dot_config/sway/config`.
Besides the user files, chezmoi manages the system:

- `.system/<layer>/<path>` is installed as `/<path>` by
  `run_onchange_before_install-system-freebsd.sh`, with sudo. Layers:
  `freebsd-desktop` (every FreeBSD desktop: seatd, dbus, cupsd, lid
  suspend after locking every Sway session, Wi-Fi taken down across
  suspend (`rc.d/wlan_suspend`), deepest C-state instead of
  powerd, power off at 5% battery, Firefox on OSS) then the hostname
  (`e14`: GENERIC-NODEBUG kernel, microcode, `i915kms` from
  `drm-612-kmod`, coretemp and acpi_ibm, Speed Shift preference by power
  source, ARC at 4 GB, and `lagg0` failing over from `re0` to the Wi-Fi
  with `re0`'s MAC). Drop-ins only (`/boot/loader.conf.d`,
  `/etc/rc.conf.d/<service>`, `/usr/local/etc/devd`, ...);
  `/etc/sysctl.conf.local` because sysctl has none. A file removed from
  the tree is removed from the system (manifest in
  `/var/db/chezmoi-system.manifest`).
- The same script handles what is not a whole file: groups video, audio,
  operator and u2f (FIDO2 keys for WebAuthn), ly in `/etc/gettytab` and
  `/etc/ttys`, `/etc/malloc.conf`, ZFS autotrim, the keys moved out of
  `/etc/rc.conf`, and handing the installer's `/etc/resolv.conf` over to
  resolvconf, which otherwise never updates it.
- Kernel, module, network and tty changes are never applied live, so an
  apply over ssh does not drop the session: the script says when a reboot
  is needed.
- Wi-Fi networks are not in the repo: `/etc/wpa_supplicant.conf` is
  created empty and never overwritten; add one with `wifi-add <ssid>`
  (asks for the passphrase, stores only the derived key).

A fresh install needs `sudo` (with `%wheel` enabled), `chezmoi` and
`git`; then `pkg upgrade` and a reboot (the kernel package must match the
installed world), `chezmoi init --apply`, `wifi-add`, and a reboot.

**Shell handoff**: machines whose login shell is managed by IT's
saltstack (reset to bash) load zsh automatically via `~/.bash_profile`
— interactive login shells `exec zsh -l`; non-interactive sessions
(scp, rsync, `ssh <command>`, salt runs) stay in bash.

**Auto tmux on ssh**: `~/.zlogin` (managed here; it sources prezto's
`zlogin` first) runs `tmux new-session -A -s main` on interactive ssh
logins, so every login creates or re-attaches the `main` session, and
detaching ends the ssh connection. It is skipped inside tmux, without a
tty (scp, rsync, `ssh <command>`) and when tmux is missing or fails to
start. To get a plain shell, run
`ssh -t <host> 'NO_SSH_TMUX=1 zsh -l'`.

For a second, independent session on the same host, `ssh-tmux <session>
[ssh options] <host>` (in `~/.local/bin`) attaches to the tmux session
named `<session>` instead of `main` — e.g. `ssh-tmux vnc -L5901:localhost:5929
<host>`. It works by setting `SSH_TMUX_SESSION` for the remote `~/.zlogin`.

**Redmine helper**: `~/.local/bin/redmine-get [-s netgate|pfsense]
<api_path>` does read-only GETs against the Redmine REST API of
redmine.netgate.com (default) or redmine.pfsense.org for the agents
(desktops and `garga-*-dev` only). The API keys are never in this repo:
macOS reads them from the Keychain (items `redmine-api-key` and
`redmine-pfsense-api-key`); other hosts read `~/.config/redmine/api-key`
and `~/.config/redmine/pfsense-api-key`, which must be mode 600 (see the
script header for the commands to create either).

**SSH agent forwarding**: enabled — remote hosts use the mac's agent to
clone from gitlab.netgate.com, so every ssh-profile host gets
`ForwardAgent yes` via `~/.ssh/agent_forward` (private keys live only on
desktop-profile hosts, m2 and e14), plus the hosts listed in
`forward_extra`: non-chezmoi ones (e.g. the `tnsr-build-*` builders).
Desktops such as e14 use their own keys, never a forwarded agent. The
mac's unmanaged `~/.ssh/config` includes the generated file with a single
`Include ~/.ssh/agent_forward` line. A forwarded agent lets root on the
remote host sign with the mac's keys while connected; set
`forward_agent = false` in `.chezmoi.toml.tmpl` and run `chezmoi init` to
turn it off. Narrower alternatives: `ProxyJump`, or destination-constrained
keys (`ssh-add -h`).

## Toolchain

`chezmoi apply` installs the LazyVim toolchain automatically (hashed
`run_onchange` scripts — they run only when the package list changes):

- **macOS**: Homebrew, installed by the script when missing, then
  `brew bundle` from `.Brewfile` (a template: the mail tools and the
  casks are desktop only). The Brewfile also holds every other formula,
  tap and cask the Mac uses, so it is the full package list; packages
  are only added, never upgraded or removed. To see what is installed
  but not listed: `chezmoi execute-template < .Brewfile | brew bundle
  cleanup --file=-`.
- **FreeBSD**: `pkg install` from `.pkg-packages`; an entry may be
  `name:repository` to pin the repository (`drm-612-kmod` from
  `FreeBSD-ports-kmods`, the nodebug kernel from `FreeBSD-base`). `hadolint` is not
  available (not in ports; Mason prebuilt binaries are Linux/macOS-only).
  `gmake` is required to build `telescope-fzf-native.nvim` (the stock
  `make` is bmake, which cannot parse GNU Makefiles); `tree-sitter-cli` is
  required by nvim-treesitter `main`; `gopls`, `lua-language-server`,
  `terraform-ls` and `ruff` provide the LSPs/formatters Mason cannot install
  here.
- **Ubuntu/Debian**: `apt-get` (`.apt-packages`) plus `bob`, the nvim version
  manager, since distro nvim (noble: 0.9.x, trixie: 0.10.x) is too old for
  current LazyVim. bob lives in `~/.local/bin` and `bob use stable` leaves the
  active nvim shim in `~/.local/bin`, ahead of `/usr/bin` in PATH (prezto zprofile).
  An existing node installation (e.g. NodeSource, which bundles npm and
  conflicts with the distro `npm` package) is detected and respected.
- **Chimera Linux**: `apk add` (`.apk-packages`) via `doas` (falls back to
  `sudo`). Chimera is musl-based — Mason's glibc prebuilt binaries mostly
  won't run, so LSPs/formatters come from system packages (`gopls`, `ruff`,
  `tree-sitter-cli`). Not packaged upstream: `shellcheck`,
  `lua-language-server` and a separate `npm` (it is bundled with `nodejs`).

Mason handles per-language tools where binaries exist; system packages
provide the toolchains and the LSPs/formatters Mason cannot install on
FreeBSD/Chimera only — on macOS, Ubuntu/Debian everything comes through
Mason. PHP support is macOS/FreeBSD only.

Terminal notes: nvim mouse selection requires mouse reporting enabled in the
terminal (iTerm2 enables it by default; make sure "Disable session-initiated
mouse reporting" is off, and that "Automatically Enable Alternate Mouse
Scroll" isn't intercepting wheel events). The Ghostty config is deployed on
desktop hosts via `~/.config/ghostty/config`. Inside tmux, clicking a URL
requires `shift+cmd+click`: the shift keeps ghostty from forwarding the
mouse event to tmux, letting it detect and open the link on the mac. For
URLs wrapped across lines inside tmux, use the URL picker (`prefix+u` or
`M-u`): it lists every URL in the pane scrollback and copies the picked
one to the mac clipboard via OSC 52.

## Updating

```sh
chezmoi update     # pull repo + apply
chezmoi edit       # edit a file in the source repo
chezmoi cd         # jump to the source repo
chezmoi diff       # preview pending changes
```

`dot_config/nvim/lazy-lock.json` is versioned so every machine
converges on the same plugin commits and fresh installs check out
exact revisions (immune to upstream tag/branch churn and to GitHub
API rate limits). After an intentional `:Lazy sync` in nvim, run
`chezmoi add ~/.config/nvim/lazy-lock.json` and commit the lock.

## Layout notes

- `dot_config/opencode/AGENTS.md` — shared global agent rules, also rendered
  into `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` and
  `~/.omp/agent/AGENTS.md`. Agent configs are deployed on desktops and
  `garga-*-dev` hosts.
- `dot_codex/` — Codex CLI config. Gruvbox Dark is the default syntax theme;
  existing settings and later `/theme` choices are preserved. The terminal
  palette comes from the terminal config (Gruvbox in Ghostty).
- `dot_config/nvim/` — LazyVim config (extras in `lazyvim.json`)
- `dot_vimrc`, `dot_vim/` — legacy vim fallback, still deployed everywhere
- `dot_local/bin/` — helper scripts, deployed to `~/.local/bin` as executables
  (`~/bin` is no longer in PATH); `hook_ctags.sh` is kept but no longer wired
  into git template hooks
- `.chezmoiscripts/` — hashed package installers per OS, the daily tmux
  config reload, the FreeBSD desktop system tree installer, and the
  poudriere nginx config (templated with each host's FQDN and gated on the
  `poudriere` flag)
- `.system/` — system files of FreeBSD desktops, one directory per layer
  (see FreeBSD desktop above); dot-directories are not deployed to `~`
- Mail — neomutt over local Maildirs (mbsync, notmuch, msmtp, gmane
  lists mirrored by `nntp-sync`), desktops only. Accounts, labels and
  lists are in `.chezmoidata/mail.yaml`; the runbook (secrets, Gmail
  settings, first sync) is `docs/mail/README.md`, with the glossary and
  ADRs next to it
  (a new host can be seeded from another one instead of a first sync;
  the runbook has the safe order). The sync runs every 5 minutes: launchd
  on macOS, a systemd user timer (`mail-sync.timer`) on Linux desktops, a
  managed crontab block on FreeBSD desktops
- headroom (macOS) — the token-saving proxy the agent aliases in prezto's
  zshrc go through. `run_onchange_after_install-headroom-darwin.sh`
  installs it with pipx and deploys its proxy once (`headroom install
  apply`, which adds the `com.headroom.default` agent and an env block
  to the shell rc files). The deployment sets
  `HEADROOM_SKIP_UPSTREAM_CHECK=1`: without it the agent stops the
  proxy, and every session going through it, whenever
  `api.anthropic.com` is unreachable. `org.rbgarga.headroom-restart`
  restarts the proxy every Sunday at 04:00
  (`~/.local/bin/headroom-restart`) to release the memory it
  accumulates, keeping the previous `runner.log` as `runner.log.0`; log
  in `~/Library/Logs/headroom-restart.log`
