#!/bin/bash
# Bootstrap a machine from scratch.
# Run from the dotfiles directory: ./install.sh [--profile desktop|remote]
#
# First run (no SSH key):  generates key, copies pubkey, exits.
# Second run (key exists): installs everything.

set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
OS="$(uname -s)"
if [[ "$OS" == Darwin ]]; then PROFILE=desktop; else PROFILE=remote; fi

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile) PROFILE="${2:?--profile needs desktop or remote}"; shift 2 ;;
    --profile=*) PROFILE="${1#--profile=}"; shift ;;
    *) echo "usage: $0 [--profile desktop|remote]" >&2; exit 2 ;;
  esac
done
case "$PROFILE" in
  desktop|remote) ;;
  *) echo "unknown profile: $PROFILE (desktop or remote)" >&2; exit 2 ;;
esac

warn() { echo "WARNING: $*"; }

# ─── Phase 0: SSH key ──────────────────────────────────────
if [[ ! -f "$HOME/.ssh/github" ]]; then
  echo "No GitHub SSH key found. Setting one up first..."
  echo ""
  "$DOTFILES/scripts/ssh-setup" github
  echo ""
  if [[ "$OS" == Darwin ]]; then
    open "https://github.com/settings/ssh/new"
  fi
  echo "Add the SSH key to GitHub (https://github.com/settings/ssh/new), then run this script again."
  exit 0
fi

# ─── Phase 1: Xcode Command Line Tools ─────────────────────
if [[ "$OS" == Darwin ]] && ! xcode-select -p &>/dev/null; then
  echo "Installing Xcode Command Line Tools..."
  xcode-select --install
  echo "Re-run this script after the installation completes."
  exit 1
fi

# ─── Phase 1b: Linux system packages ───────────────────────
if [[ "$OS" == Linux ]]; then
  if command -v apt-get &>/dev/null; then
    missing=()
    for pkg in build-essential ca-certificates curl file git procps zsh \
      docker.io docker-buildx docker-compose-v2; do
      [[ "$(dpkg-query -W -f '${db:Status-Status}' "$pkg" 2>/dev/null)" == installed ]] || missing+=("$pkg")
    done
    if (( ${#missing[@]} )); then
      echo "Installing system packages: ${missing[*]}..."
      sudo apt-get update -q
      # docker.io conflicts with Docker's own docker-ce packages, and -y alone
      # would remove those.
      sudo apt-get install -y -q --no-remove "${missing[@]}"
    fi
  else
    warn "no apt-get — install Homebrew's requirements, zsh and Docker (with buildx and compose) yourself"
  fi

  user="$(id -un)"
  if getent group docker >/dev/null && ! grep -qw docker <<<"$(id -nG "$user")"; then
    sudo usermod -aG docker "$user"
    echo "added $user to the docker group: log in again, and run \`hc server stop\` if herdr-core runs, for its terminals to get it"
  fi
  zsh_path="$(command -v zsh || true)"
  if [[ -n "$zsh_path" && "$(getent passwd "$user" | cut -d: -f7)" != */zsh ]]; then
    sudo chsh -s "$zsh_path" "$user"
    echo "login shell set to $zsh_path"
  fi
fi

# ─── Phase 2: Homebrew ─────────────────────────────────────
if ! command -v brew &>/dev/null; then
  echo "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

if [[ -f /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
elif [[ -f /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# ─── Phase 3: Brew Bundle ──────────────────────────────────
echo "Running brew bundle..."
if [[ "$PROFILE" == desktop ]]; then
  brew bundle --file="$DOTFILES/Brewfile"
else
  grep -v '^cask ' "$DOTFILES/Brewfile" | brew bundle --file=-
fi

# ─── Phase 4: Oh My Zsh ────────────────────────────────────
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  echo "Installing Oh My Zsh..."
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# ─── Phase 5: atelier ──────────────────────────────────────
# A checkout you work in: cloned once, never pulled here, built as it stands.
ATELIER_DIR="${ATELIER_DIR:-$HOME/Developer/perso/atelier}"
export PATH="$HOME/.cargo/bin:$PATH"
if ! command -v cargo &>/dev/null; then
  echo "Installing Rust via rustup..."
  curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs | sh -s -- -y --no-modify-path
fi
if [[ ! -d "$ATELIER_DIR/.git" ]]; then
  echo "Cloning atelier into $ATELIER_DIR..."
  mkdir -p "$(dirname "$ATELIER_DIR")"
  git clone git@github.com:GauthierDoppler/atelier.git "$ATELIER_DIR"
fi
cargo install --locked --path "$ATELIER_DIR" --root "$HOME/.local"

# ─── Phase 6: Links and stubs ──────────────────────────────
"$HOME/.local/bin/atelier" setup --repo "$DOTFILES" --profile "$PROFILE"

# macOS scans ~/Library/Keyboard Layouts/ at login and its input-source daemon
# does not reliably follow a symlink there, so the layout is copied.
copy_bundle() {
  local src="$DOTFILES/$1"
  local dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] && diff -rq "$src" "$dest" &>/dev/null; then
    echo "copy ok: $dest"
    return 0
  fi
  if [ -L "$dest" ]; then
    rm "$dest"
  elif [ -e "$dest" ]; then
    echo "backup: $dest -> ${dest}.bak"
    rm -rf "${dest}.bak"
    mv "$dest" "${dest}.bak"
  fi
  cp -R "$src" "$dest"
  echo "copied: $dest <- $src"
}

# Keyboard layout (AZERTY with an unshifted number row — the tmux Prefix + 1..9
# bindings depend on it). Installing it does not SELECT it: that is a one-time
# manual step in System Settings → Keyboard → Input Sources. Writing
# AppleEnabledInputSources / AppleSelectedInputSources with `defaults` is cached
# by the input-source daemon, needs a logout to take, and half-works meanwhile.
if [[ "$PROFILE" == desktop && "$OS" == Darwin ]]; then
  copy_bundle "keyboard/FR-AZERTY-num.bundle" "$HOME/Library/Keyboard Layouts/FR-AZERTY-num.bundle"
fi

# ─── Phase 6b: Claude Code settings ────────────────────────
# Runs after the links so statusline-custom.sh and hooks/ already resolve.
"$HOME/.local/bin/atelier" claude-settings-sync --repo "$DOTFILES" \
  || warn "atelier claude-settings-sync failed — ~/.claude/settings.json not regenerated"

# ─── Phase 7: Switch remote to SSH ─────────────────────────
current_remote="$(git -C "$DOTFILES" remote get-url origin 2>/dev/null || true)"
if [[ "$current_remote" == https://* ]]; then
  git -C "$DOTFILES" remote set-url origin git@github.com:GauthierDoppler/dotfiles.git
  echo "switched remote to SSH"
fi

# ─── Phase 8: bun ──────────────────────────────────────────
if ! command -v bun &>/dev/null; then
  echo "Installing bun..."
  curl -fsSL https://bun.sh/install | bash
fi

# ─── Phase 9: Node LTS via fnm ─────────────────────────────
# Named, not inferred: fnm reads the shell from the process tree, which fails
# without a parent shell (nohup, a fresh VM).
eval "$(fnm env --shell bash)"
if ! grep -q lts-latest <<<"$(fnm ls 2>/dev/null)"; then
  echo "Installing Node LTS via fnm..."
  fnm install --lts
fi
fnm default lts-latest 2>/dev/null || true

# ─── Phase 10: Global packages ─────────────────────────────
# Claude Code: native installer into ~/.local/bin, self-updating, no Node.
# Checked by path, not command -v, so an older npm copy does not skip it.
if [[ ! -x "$HOME/.local/bin/claude" ]]; then
  echo "Installing Claude Code CLI..."
  curl -fsSL https://claude.ai/install.sh | bash
fi
if npm ls -g @anthropic-ai/claude-code &>/dev/null; then
  echo "Removing the npm Claude Code CLI (replaced by the native install)..."
  npm uninstall -g @anthropic-ai/claude-code
fi

if ! command -v agent-browser &>/dev/null; then
  echo "Installing agent-browser..."
  npm install -g --allow-scripts=agent-browser agent-browser
fi

# Herdr: its own installer (app + herdr-core), self-updating afterwards.
if [[ "$PROFILE" == desktop && ! -e "$HOME/.local/bin/herdr-app" ]]; then
  echo "Installing Herdr..."
  curl -fsSL https://releases.herdr.dev/app/install.sh | sh
fi
if [[ "$PROFILE" == remote && ! -x "$HOME/.local/bin/herdr-core" ]]; then
  echo "Installing herdr-core..."
  curl -fsSL https://releases.herdr.dev/core/install.sh | sh
fi
rm -f "$HOME/.local/bin/grove"
if [[ "$PROFILE" == desktop ]]; then
  "$HOME/.local/bin/atelier" herdr install || warn "atelier herdr install failed — cmd-o has no mod"
fi

# ─── Phase 10b: Services ───────────────────────────────────
if [[ "$PROFILE" == desktop ]]; then
  "$HOME/.local/bin/atelier" service install --repo "$DOTFILES" \
    || warn "atelier service install failed — see above"
fi

# ─── Phase 11: App registration ────────────────────────────
if [[ "$OS" == Darwin && -d "$DOTFILES/dot_claude/hooks/ClaudeCodeNotifier.app" ]]; then
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$DOTFILES/dot_claude/hooks/ClaudeCodeNotifier.app"
  echo "registered: ClaudeCodeNotifier.app"
fi

echo ""
echo "Done! Open a new terminal or run: exec zsh"
