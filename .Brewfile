# Homebrew packages for macOS, installed by `brew bundle` from
# .chezmoiscripts/run_onchange_before_install-packages-darwin.sh.tmpl;
# editing this file reruns it. Packages left out are not uninstalled:
# `chezmoi execute-template < .Brewfile | brew bundle cleanup --file=-`
# lists them.

tap "anomalyco/tap"
tap "can1357/tap"
tap "hashicorp/tap"

# LazyVim toolchain (see README, Toolchain)
brew "neovim"
brew "git"
brew "ripgrep"
brew "fd"
brew "fzf"
brew "lazygit"
brew "node"
brew "go"
brew "python@3.15"
# headroom runs on 3.14: onnxruntime, which its proxy needs, has no
# 3.15 build yet
brew "python@3.14"
brew "pipx"
brew "php"
brew "cmake"
brew "shellcheck"
brew "shfmt"
brew "golangci-lint"
brew "hadolint"
brew "jq"
brew "bash"
brew "luarocks"
brew "tree-sitter-cli"
brew "universal-ctags"
brew "cscope"
brew "black"
brew "ruff"
brew "prettier"
brew "vite"
brew "bun"
brew "uv"

# Build tools
brew "autoconf"
brew "automake"
brew "libtool"
brew "make"
brew "coreutils"

# Git and forges
brew "gh"
brew "glab"
brew "git-filter-repo"
brew "git-lfs"
brew "tig"
brew "colordiff"

# Shell and terminal
brew "chezmoi"
brew "tmux"
brew "mosh"
brew "glow"
brew "gnupg"
brew "pinentry-mac"
brew "tectonic"

# Network
brew "iperf3"
brew "nmap"
brew "rsync"
brew "ssh-copy-id"
brew "telnet"
brew "wget"
brew "tiger-vnc"
brew "weechat"

# Infra and AI agents
brew "hashicorp/tap/packer"
brew "hashicorp/tap/terraform"
brew "anomalyco/tap/opencode"
brew "can1357/tap/omp"
brew "skills"
{{- if .desktop }}

# Mail: neomutt over local Maildirs (docs/mail/README.md)
brew "neomutt"
brew "isync"
brew "msmtp"
brew "notmuch"
brew "w3m"
brew "urlscan"
brew "openvi"

# Telegram in a tab of kitty, held by its daemon
brew "tele"

# Apps
cask "claude"
cask "claude-code"
cask "ghostty"
cask "kitty"
cask "font-meslo-lg-nerd-font"
cask "karabiner-elements"
cask "raycast"
cask "viscosity"
cask "turbovnc-viewer"
cask "discord"
cask "element"
cask "calibre"
cask "musescore"
cask "onyx"
cask "whatcable"
{{- end }}
