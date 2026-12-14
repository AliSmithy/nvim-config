# Notes for AI Agents

Preferences and past decisions for maintaining this config (please respect them):

- **Do not change the terminal font.** A previous attempt switched XFCE Terminal to
  "JetBrainsMono Nerd Font Mono" and it rendered with huge letter spacing. The terminal stays on
  `Monospace 12`; icons come only from the Symbols Nerd Font fallback. Never call `xfconf-query` on fonts.
- Behave like VS Code where reasonable (Ctrl+S, Ctrl+P, Ctrl+B, Ctrl+F, F2, F12, Tab to accept, ...).
- Absolute line numbers (`relativenumber = false`); relative numbers are not desired.
- `Space q` quits everything (`:qa`), `Space x` closes only the current buffer/tab.
- Sessions: running `nvim` with no file arguments restores that folder's last open files and the tree
  (if it was open). Saved to `~/.local/state/nvim/sessions/` on `BufEnter`/`BufWritePost`/`FocusLost`/`VimLeavePre`,
  so closing the terminal window directly still keeps it. `:SessionDelete` forgets the current folder's session.
  The tree is not stored in the session (placeholder is removed and the real tree reopened via `g:Tree_open`).
  Note: `satellite.nvim` uses floating windows; ignore floats when counting windows in tests.
- Farsi/Persian text: `arabicshape = false` in `nvim/lua/config/options.lua` so XFCE Terminal (VTE) does the
  letter joining; Neovim's own shaping showed Persian letters unjoined. Don't turn it back on.
- Changes made outside Neovim (git, other editors, AI agents) must show up on their own: `autocmds.lua`
  runs `checktime` and reloads `nvim-tree` on focus/`BufEnter` and every 2 seconds. Unmodified buffers reload
  silently; a buffer with unsaved edits prompts instead of being overwritten.
- Everything must stay reproducible on another Debian machine: any new dependency goes into
  `install.sh`, any new plugin gets its own file in `nvim/lua/plugins/`, and every new keymap gets a row
  in the Keys table in `README.md` (and keep `README.fa.md` in sync with `README.md`). Update both READMEs in the same change.
- No passwordless sudo on the maintainer's machine; anything needing root belongs in the `apt` step of `install.sh`.

## How to add things

- **Plugin:** create `nvim/lua/plugins/<feature>.lua` returning a `lazy.nvim` spec (lazy-load with
  `event`/`cmd`/`keys` when possible), then run `nvim --headless "+Lazy! install" +qa`. `lazy-lock.json`
  updates automatically; keep it committed.
- **Language server:** add the lspconfig name to `ensure_installed` in `nvim/lua/plugins/lsp.lua` and the Mason package
  name to the `MasonInstall` line in `install.sh`. Per-server settings go through
  `vim.lsp.config("<name>", {...})` before the `mason-lspconfig` setup call.
- **Treesitter parser:** add it to the list in `nvim/lua/plugins/treesitter.lua` and the same list in `install.sh`.
- **Theme tweaks:** `nvim/lua/plugins/colorscheme.lua` (`flavour` = `latte` | `frappe` | `macchiato` | `mocha`).

## Gotchas

- Requires Neovim >= 0.11 (currently 0.12.x): uses `vim.lsp.config`, `vim.hl`, and `nvim-treesitter` `main` branch API.
- Terminals usually can't distinguish `Ctrl+Shift+<key>` from `Ctrl+<key>`, so VS Code's `Ctrl+Shift` shortcuts
  are mapped to `Space`-leader keys instead (e.g. project search is `Space f g`).
- `Ctrl+/` arrives as `<C-_>` in many terminals; both are mapped.
- `Ctrl+F` is remapped from Vim's page-down to search-in-file.

## Testing a change without opening the UI

```bash
nvim --headless "+Lazy! install" +qa
nvim --headless some/file.lua -c 'sleep 2' -c 'messages' -c qa   # shows load errors
nvim -c checkhealth
```
