#!/usr/bin/env bash
# Sets up or removes this Neovim config on a Linux machine (apt auto-install on Debian/Ubuntu).
# Usage: ./install.sh                    (full setup)
#        ./install.sh --no-apt           (skip installing system packages with sudo)
#        ./install.sh --fresh            (move plugins/cache/state to a dated backup, then reinstall)
#        ./install.sh --uninstall        (unlink config, restore previous backup if any, remove nvim data/cache)
#        ./install.sh --uninstall --all  (also remove Neovim binary, tree-sitter-cli, and icon font)
# Options can be combined: ./install.sh --fresh --no-apt
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]
  --no-apt           Skip installing system packages with sudo/apt
  --fresh            Back up ~/.local/{share,state}/nvim & ~/.cache/nvim, then reinstall
  --uninstall        Remove this config symlink (restore backup if found) and Neovim data/state/cache
  --uninstall --all  Also remove Neovim binary, tree-sitter-cli, fd symlink, and Nerd Font symbols
  -h, --help         Show this help
EOF
}

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NO_APT=0; FRESH=0; UNINSTALL=0; ALL=0
for arg in "$@"; do
  case "$arg" in
    --no-apt)    NO_APT=1 ;;
    --fresh)     FRESH=1 ;;
    --uninstall) UNINSTALL=1 ;;
    --all)       ALL=1 ;;
    -h|--help)   usage; exit 0 ;;
    *) echo "Unknown option: $arg"; usage; exit 1 ;;
  esac
done

if [[ $ALL -eq 1 && $UNINSTALL -eq 0 ]]; then
  echo "--all can only be used together with --uninstall"
  exit 1
fi
if [[ $UNINSTALL -eq 1 && ( $FRESH -eq 1 || $NO_APT -eq 1 ) ]]; then
  echo "--uninstall cannot be combined with --fresh or --no-apt"
  exit 1
fi

LOCAL="$HOME/.local"
ORIG_PATH="$PATH"
step() { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }

# Uninstall mode
if [[ $UNINSTALL -eq 1 ]]; then
  step "Removing config symlink"
  if [[ -L "$HOME/.config/nvim" && "$(readlink -f "$HOME/.config/nvim")" == "$DIR/nvim" ]]; then
    rm "$HOME/.config/nvim"
    echo "Removed symlink ~/.config/nvim"
  elif [[ -e "$HOME/.config/nvim" || -L "$HOME/.config/nvim" ]]; then
    echo "Leaving ~/.config/nvim untouched (does not point to $DIR/nvim)"
  else
    echo "~/.config/nvim does not exist"
  fi

  if [[ ! -e "$HOME/.config/nvim" && ! -L "$HOME/.config/nvim" ]]; then
    shopt -s nullglob
    baks=("$HOME/.config/nvim.bak-"*)
    shopt -u nullglob
    if [[ ${#baks[@]} -gt 0 ]]; then
      latest="${baks[${#baks[@]}-1]}"
      mv "$latest" "$HOME/.config/nvim"
      echo "Restored previous config from $latest"
    fi
  fi

  step "Removing Neovim plugins, state, and cache"
  rm -rf "$HOME/.local/share/nvim" "$HOME/.local/state/nvim" "$HOME/.cache/nvim"

  if [[ $ALL -eq 1 ]]; then
    step "Removing installed Neovim binary, tools, and icon font"
    if [[ -L "$LOCAL/bin/nvim" && "$(readlink "$LOCAL/bin/nvim")" == "$LOCAL/opt/nvim-linux-"* ]]; then
      rm "$LOCAL/bin/nvim"
    fi
    rm -rf "$LOCAL/opt/nvim-linux-x86_64" "$LOCAL/opt/nvim-linux-arm64"

    if [[ -d "$LOCAL/lib/node_modules/tree-sitter-cli" ]] && command -v npm >/dev/null; then
      npm uninstall -g --prefix "$LOCAL" tree-sitter-cli >/dev/null 2>&1 || true
    fi
    if [[ -L "$LOCAL/bin/fd" && "$(readlink "$LOCAL/bin/fd")" == *fdfind ]]; then
      rm "$LOCAL/bin/fd"
    fi

    rm -rf "$HOME/.local/share/fonts/NerdFontsSymbolsOnly"
    rm -f "$HOME/.config/fontconfig/conf.d/10-nerd-font-symbols.conf"
    if command -v fc-cache >/dev/null; then
      fc-cache -f >/dev/null
    fi
    echo "System apt packages were left installed to avoid breaking other tools."
  fi

  step "Uninstall complete. The repo folder ($DIR) was not deleted."
  exit 0
fi

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "This installer currently supports Linux only (detected: $(uname -s))."
  echo "You can still symlink ./nvim to ~/.config/nvim manually and install Neovim >= 0.11."
  exit 1
fi

mkdir -p "$LOCAL/bin" "$LOCAL/opt" "$HOME/.config"
export PATH="$LOCAL/bin:$PATH"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# 0. Fresh start: move Neovim's data/state/cache aside (the config in this folder is never touched)
if [[ $FRESH -eq 1 ]]; then
  stamp="$(date +%Y%m%d-%H%M%S)"
  bakroot="$HOME/.local/share/nvim-fresh-backup-$stamp"
  step "Fresh install: moving old Neovim data to $bakroot"
  mkdir -p "$bakroot"
  for d in "$HOME/.local/share/nvim" "$HOME/.local/state/nvim" "$HOME/.cache/nvim"; do
    [[ -e "$d" ]] && mv "$d" "$bakroot/$(echo "${d#$HOME/.}" | tr '/' '_')"
  done
  echo "Plugins, language servers, sessions, undo history and caches will be reinstalled/recreated."
  echo "Delete $bakroot once everything works."
fi

# 1. System packages
if [[ $NO_APT -eq 0 ]] && command -v apt-get >/dev/null; then
  step "Installing system packages (sudo)"
  pkgs=(git curl unzip tar gcc make ripgrep fd-find xclip fontconfig)
  command -v npm >/dev/null || pkgs+=(nodejs npm)
  sudo apt-get update
  sudo apt-get install -y "${pkgs[@]}"
fi
# Debian names fd "fdfind"; expose it as "fd"
if command -v fdfind >/dev/null && ! command -v fd >/dev/null; then
  ln -sf "$(command -v fdfind)" "$LOCAL/bin/fd"
fi

# Verify core tools are available (especially when running with --no-apt)
missing=()
for cmd in git curl unzip tar; do
  command -v "$cmd" >/dev/null || missing+=("$cmd")
done
if [[ ${#missing[@]} -gt 0 ]]; then
  echo "Missing required tools: ${missing[*]}. Install them and re-run."
  exit 1
fi

# 2. Latest stable Neovim (Debian's package is too old for current plugins)
step "Installing latest Neovim into $LOCAL/opt"
case "$(uname -m)" in
  x86_64) NV=nvim-linux-x86_64 ;;
  aarch64|arm64) NV=nvim-linux-arm64 ;;
  *) echo "Unsupported CPU: $(uname -m)"; exit 1 ;;
esac
curl -fL -o "$tmp/nvim.tgz" "https://github.com/neovim/neovim/releases/latest/download/$NV.tar.gz"
rm -rf "$LOCAL/opt/$NV"
tar xzf "$tmp/nvim.tgz" -C "$LOCAL/opt"
ln -sf "$LOCAL/opt/$NV/bin/nvim" "$LOCAL/bin/nvim"
nvim --version | head -1

# 3. tree-sitter CLI (needed to build syntax parsers)
if ! command -v tree-sitter >/dev/null; then
  if command -v npm >/dev/null; then
    step "Installing tree-sitter CLI"
    npm install -g --prefix "$LOCAL" tree-sitter-cli
  else
    echo "Warning: neither tree-sitter nor npm found; Treesitter parser builds may fail."
  fi
fi

# 4. Icon glyphs (Nerd Font symbols only). The terminal keeps its own font;
#    fontconfig uses these just for the icons, so nothing else changes.
FONT_DIR="$HOME/.local/share/fonts/NerdFontsSymbolsOnly"
if [[ ! -d "$FONT_DIR" ]]; then
  step "Installing Nerd Font icon symbols"
  curl -fL -o "$tmp/symbols.zip" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/NerdFontsSymbolsOnly.zip
  mkdir -p "$FONT_DIR"
  unzip -oq "$tmp/symbols.zip" -d "$FONT_DIR"
fi
# Tell fontconfig to use these for icon code points
mkdir -p "$HOME/.config/fontconfig/conf.d"
cp "$FONT_DIR/10-nerd-font-symbols.conf" "$HOME/.config/fontconfig/conf.d/"
if command -v fc-cache >/dev/null; then
  fc-cache -f >/dev/null
else
  echo "Note: fc-cache not found; skipping font cache refresh."
fi

# 5. Link the config (back up any existing one)
step "Linking ~/.config/nvim -> $DIR/nvim"
if [[ -e "$HOME/.config/nvim" && "$(readlink -f "$HOME/.config/nvim")" != "$DIR/nvim" ]]; then
  bak="$HOME/.config/nvim.bak-$(date +%Y%m%d-%H%M%S)"
  mv "$HOME/.config/nvim" "$bak"
  echo "Old config moved to $bak"
fi
ln -sfn "$DIR/nvim" "$HOME/.config/nvim"

# 6. Plugins, parsers, language servers
step "Installing plugins"
if [[ -f "$DIR/nvim/lazy-lock.json" ]]; then
  nvim --headless "+Lazy! restore" +qa   # exact versions from lazy-lock.json
else
  nvim --headless "+Lazy! sync" +qa
fi
step "Installing syntax parsers"
nvim --headless -c "lua require('nvim-treesitter').install({ 'bash','c','cpp','css','dockerfile','go','html','javascript','json','lua','markdown','markdown_inline','python','rust','toml','tsx','typescript','vim','vimdoc','yaml' }):wait(600000)" -c qa
step "Installing language servers"
nvim --headless -c "MasonInstall lua-language-server pyright typescript-language-server bash-language-server json-lsp html-lsp css-lsp" -c qa

if [[ ":$ORIG_PATH:" != *":$LOCAL/bin:"* ]]; then
  echo
  echo "Note: $LOCAL/bin is not currently in your PATH."
  echo "Add this line to ~/.bashrc or ~/.zshrc so 'nvim' uses the newly installed version:"
  echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
fi
step "Done. Open a new terminal and run: nvim"
