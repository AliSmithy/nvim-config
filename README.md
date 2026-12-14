**English** | [فارسی](README.fa.md)

# Neovim Config (Catppuccin Mocha)

A clean, modular Neovim configuration built to feel familiar to anyone coming from **VS Code / Cursor**, with a one-shot installer for Linux.

The repo folder is the single source of truth: `~/.config/nvim` is symlinked to `./nvim`, so editing files here updates your live setup immediately.

![Neovim Config Screenshot](assets/screenshot.png)

## Highlights

- **VS Code-friendly shortcuts:** `Ctrl+S` save, `Ctrl+P` file picker, `Ctrl+B` sidebar, `Ctrl+F` search in file, `Ctrl+/` comment, `F2` rename, `F12` go to definition, `Tab`/`Enter` completion.
- **Catppuccin Mocha UI:** statusline (`lualine`), top tabs (`bufferline`), keybinding hints (`which-key`), indent guides, file icons, and a right-side minimap scrollbar (`satellite.nvim`) with git/diagnostic markers.
- **LSP, completion & formatting:** `mason.nvim`, `nvim-lspconfig`, `blink.cmp`, `conform.nvim`, and `nvim-treesitter` (`main` branch).
- **Per-folder sessions:** running `nvim` with no arguments restores that directory's open files, splits, and file tree (`:SessionDelete` to reset).
- **Auto-reload external changes:** automatically picks up file/git changes made outside Neovim (e.g. from git commands, other editors, or AI coding agents).
- **Keeps your terminal font untouched:** installs only Nerd Font *icon symbols* via `fontconfig` fallback.

## Requirements

- **OS:** Linux (`x86_64` or `arm64`) — tested on Debian 13 ("trixie") and Ubuntu.
  - On Debian/Ubuntu, `./install.sh` installs system packages via `apt` automatically.
  - On other Linux distros (Arch, Fedora, etc.), install the prerequisites manually (`git`, `curl`, `unzip`, `tar`, `gcc`, `make`, `ripgrep`, `fd`, `nodejs`, `npm`, `fontconfig`, plus `xclip` on X11 or `wl-clipboard` on Wayland) and run `./install.sh --no-apt`.
  - On **Wayland**, install `wl-clipboard` so system clipboard sharing (`unnamedplus`) works.
- **Neovim:** `>= 0.11` (the installer downloads the latest stable release to `~/.local/opt` automatically).

## Quick Start

```bash
git clone https://github.com/AliSmithy/nvim-config.git
cd nvim-config

./install.sh            # full setup: apt packages (sudo), Neovim, icon font, plugins, parsers, LSPs
./install.sh --no-apt   # skip apt (for non-Debian distros or when sudo isn't available)
./install.sh --fresh    # repair a broken setup: backs up ~/.local/{share,state}/nvim & ~/.cache/nvim,
                        # then reinstalls everything (can be combined with --no-apt)
```

Make sure `~/.local/bin` is in your `$PATH` (if `nvim` isn't found in a new terminal, add `export PATH="$HOME/.local/bin:$PATH"` to your `~/.bashrc` or `~/.zshrc`), then open a new terminal and run:

```bash
nvim
```

### Uninstall / Restore Previous Config

```bash
./install.sh --uninstall        # unlink ~/.config/nvim (restores latest ~/.config/nvim.bak-* if found)
                                # and remove ~/.local/{share,state}/nvim & ~/.cache/nvim
./install.sh --uninstall --all  # also remove the installed Neovim binary, tree-sitter-cli, and icon font
```

Neither command deletes this repo folder or system `apt` packages.

## Folder Layout

```
install.sh                 one-shot setup script (idempotent, safe to re-run)
README.md                  this file
README.fa.md               Persian (Farsi) README
AGENTS.md                  notes for AI coding agents maintaining this repo
LICENSE                    MIT license
.gitignore                 ignores swap/backup/OS junk files
assets/                    screenshots for the READMEs
nvim/                      the config (symlinked to ~/.config/nvim)
  init.lua                 sets Space as leader, loads config.* modules
  lazy-lock.json           pinned plugin versions (kept in git for reproducibility)
  lua/config/
    options.lua            editor options + diagnostic display
    keymaps.lua            global keymaps (VS Code style ones at the top)
    autocmds.lua           highlight on yank; auto-reload files + file tree on external changes
    lazy.lua               bootstraps lazy.nvim, imports lua/plugins/*
    session.lua            per-folder session save/restore (open files, splits, file tree)
  lua/plugins/             one file per feature, each returns a lazy.nvim spec
    colorscheme.lua        catppuccin (flavour: mocha)
    ui.lua                 lualine, bufferline (tabs), which-key, indent guides, devicons
    explorer.lua           nvim-tree with VS Code style Left/Right arrow behavior
    telescope.lua          fuzzy finder (files, grep, buffers, ...)
    treesitter.lua         nvim-treesitter (main branch) + parser list
    lsp.lua                mason + mason-lspconfig + nvim-lspconfig, LSP keymaps, conform
    completion.lua         blink.cmp (Tab/Enter accept)
    editor.lua             autopairs, gitsigns (+ hunk keys), toggleterm
    scrollbar.lua          satellite.nvim (right-side markers for git/diagnostics/search)
```

## What `install.sh` Does

1. *(Unless `--no-apt`)* `apt` installs: `git curl unzip tar gcc make ripgrep fd-find xclip fontconfig` (plus `nodejs`/`npm` if `npm` isn't installed), and links `fdfind` to `~/.local/bin/fd`.
2. Downloads the latest stable Neovim tarball to `~/.local/opt/nvim-linux-<arch>` and links `~/.local/bin/nvim`.
3. Installs `tree-sitter-cli` via `npm -g --prefix ~/.local` (required by `nvim-treesitter` `main`).
4. Installs "Symbols Nerd Font" (icons only) to `~/.local/share/fonts/NerdFontsSymbolsOnly` and configures `fontconfig` fallback so your terminal font stays unchanged.
5. Backs up any existing `~/.config/nvim` to `~/.config/nvim.bak-<timestamp>` and symlinks `./nvim`.
6. Runs headless Neovim to restore plugins from `lazy-lock.json`, install Treesitter parsers, and install default LSP servers via Mason.

## Keybindings

`Space` is the leader key — press `Space` and pause to see available bindings via `which-key`.

| Key | Action |
|---|---|
| `Ctrl+S` | Save |
| `Ctrl+P` / `Space Space` | Find file |
| `Space f f` | Find file (including hidden files) |
| `Ctrl+F` | Find in current file (then `n` / `N` for next / previous) |
| `Space f g` | Search text in project |
| `Space f b` | Open buffers (tabs) |
| `Space f r` | Recent files |
| `Space f d` | Problems (diagnostics) |
| `Space f k` | Search keymaps |
| `Ctrl+B` | Toggle file explorer |
| `Space e` | Reveal current file in explorer |
| `Right` / `l` *(in explorer)* | Expand folder, step into open folder, preview file |
| `Left` / `h` *(in explorer)* | Collapse folder, or go to parent folder (stops at project root) |
| `Shift+L` / `Shift+H` | Next / previous tab |
| `Space x` | Close tab |
| `Space q` | Quit Neovim (prompts on unsaved files) |
| `Space w` | Save |
| `Ctrl+/` | Toggle comment |
| `Alt+J` / `Alt+K` | Move line / selection down / up |
| `Ctrl+\` | Toggle terminal |
| `] h` / `[ h` | Jump to next / previous git hunk |
| `Space g p` | Preview git hunk |
| `Space g r` | Undo git hunk |
| `Space g b` | Git blame for current line |
| `Tab` or `Enter` | Accept completion |
| `F12` or `gd` | Go to definition |
| `Shift+F12` or `gr` | References |
| `F2` or `Space c r` | Rename symbol |
| `K` | Hover docs |
| `Space c d` | Show line diagnostics |
| `Ctrl+.` or `Space c a` | Code action / quick fix |
| `Alt+Shift+F` or `Space c f` | Format file |
| `Ctrl+H/J/K/L` | Move between split windows |

Useful commands: `:Lazy` (plugins), `:Mason` (language servers), `:SessionDelete` (reset folder session), `:checkhealth`.

## Customization

- **Theme flavour:** Change `flavour` in `nvim/lua/plugins/colorscheme.lua` (`latte`, `frappe`, `macchiato`, `mocha`).
- **Relative line numbers:** Set `o.relativenumber = true` in `nvim/lua/config/options.lua`.
- **Add a plugin:** Drop a new file in `nvim/lua/plugins/<name>.lua` returning a `lazy.nvim` spec.
- **Add a language server:** Add it to `ensure_installed` in `nvim/lua/plugins/lsp.lua` (and optionally the `MasonInstall` line in `install.sh`), or install interactively with `:Mason`.
- **Add a Treesitter parser:** Add it to `nvim/lua/plugins/treesitter.lua` (and `install.sh`).
- **Persian/Arabic shaping:** `o.arabicshape = false` in `nvim/lua/config/options.lua` lets VTE-based terminals (GNOME/XFCE Terminal) shape text properly; set it to `true` if you use a terminal without built-in shaping.
- **External file polling:** `nvim/lua/config/autocmds.lua` polls `checktime` and refreshes `nvim-tree` every 2 seconds. You can increase the interval or remove the timer if you work in very large monorepos.
- **Note on `Ctrl+F`:** Remapped from Vim's default page-down to search-in-file (`/`) for VS Code familiarity. Edit `nvim/lua/config/keymaps.lua` if you prefer Vim's default.

## License

[MIT](LICENSE)
