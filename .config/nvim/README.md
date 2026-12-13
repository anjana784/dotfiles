# Neovim Configuration

> Lazy-loaded modular setup powered by [lazy.nvim](https://github.com/folke/lazy.nvim)

## Keybindings

Leader key: `<space>`

### General

| Key | Action |
|-----|--------|
| `jj` | Exit insert mode |
| `<C-_>` | Toggle line comment |
| `<leader>cs` | Clear search highlights |
| `<leader>+` | Increment number |
| `<leader>-` | Decrement number |
| `<leader>r` | Reload Neovim config |

### Substitute

| Key | Mode | Action |
|-----|------|--------|
| `s` | `n` | Substitute with motion |
| `ss` | `n` | Substitute line |
| `S` | `n` | Substitute to end of line |
| `s` | `x` | Substitute selection |

### Surround (nvim-surround)

| Key | Mode | Action |
|-----|------|--------|
| `ys<motion><char>` | `n` | Add surround |
| `ds<char>` | `n` | Delete surround |
| `cs<char><char>` | `n` | Change surround |

### Window Management

| Key | Action |
|-----|--------|
| `<leader>sv` | Split vertically |
| `<leader>sh` | Split horizontally |
| `<leader>se` | Make splits equal |
| `<leader>sx` | Close current split |
| `<leader>sm` | Maximize/minimize split |

### Tab Management

| Key | Action |
|-----|--------|
| `<leader>to` | New tab |
| `<leader>tx` | Close tab |
| `<leader>tn` | Next tab |
| `<leader>tp` | Previous tab |
| `<leader>tf` | Move buffer to new tab |

### File Explorer (nvim-tree) — `<leader>e`

| Key | Action |
|-----|--------|
| `<leader>ee` | Toggle explorer |
| `<leader>ef` | Find current file in explorer |
| `<leader>ec` | Collapse explorer |
| `<leader>er` | Refresh explorer |

### File Finding (fzf-lua) — `<leader>f`

| Key | Action |
|-----|--------|
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fc` | Find in Neovim config |
| `<leader>fo` | Recent files |

### LSP

| Key | Mode | Action |
|-----|------|--------|
| `gd` | `n` | Goto definition |
| `gri` | `n` | Goto implementation |
| `grr` | `n` | Goto references |
| `grD` | `n` | Goto declaration |
| `grt` | `n` | Goto type definition |
| `gO` | `n` | Document symbols |
| `gW` | `n` | Workspace symbols |
| `cr` | `n` | Rename symbol |
| `ca` | `n/x` | Code action |
| `gl` | `n` | Diagnostic float |
| `gh` | `n` | Hover documentation |
| `<leader>th` | `n` | Toggle inlay hints |

### Git — Hunks (gitsigns) — `<leader>h`

| Key | Mode | Action |
|-----|------|--------|
| `]c` | `n` | Next hunk |
| `[c` | `n` | Previous hunk |
| `<leader>hs` | `n/v` | Stage hunk |
| `<leader>hr` | `n/v` | Reset hunk |
| `<leader>hS` | `n` | Stage buffer |
| `<leader>hR` | `n` | Reset buffer |
| `<leader>hu` | `n` | Undo stage hunk |
| `<leader>hp` | `n` | Preview hunk |
| `<leader>hb` | `n` | Blame line |
| `<leader>hB` | `n` | Toggle line blame |
| `<leader>hd` | `n` | Diff this |
| `<leader>hD` | `n` | Diff this (vs HEAD) |
| `ih` | `o/x` | Select hunk |

### Git — Lazygit — `<leader>g`

| Key | Action |
|-----|--------|
| `<leader>gg` / `<leader>lg` | Toggle lazygit |
| `<leader>gf` | Lazygit current file |
| `<leader>gF` | Lazygit filter current file |

### Git — Diffview — `<leader>g`

| Key | Action |
|-----|--------|
| `<leader>gd` | Open diffview |
| `<leader>gD` | Close diffview |
| `<leader>gh` | File history |
| `<leader>gH` | Branch history |

### Diagnostics (Trouble) — `<leader>x`

| Key | Action |
|-----|--------|
| `<leader>xw` | Workspace diagnostics |
| `<leader>xd` | Document diagnostics |
| `<leader>xq` | Quickfix list |
| `<leader>xl` | Location list |
| `<leader>xt` | Todo comments |

### Todo Comments

| Key | Action |
|-----|--------|
| `]t` | Next todo |
| `[t` | Previous todo |

---

## Plugin List

| Plugin | Purpose |
|--------|---------|
| [lazy.nvim](https://github.com/folke/lazy.nvim) | Plugin manager |
| [tokyonight.nvim](https://github.com/folke/tokyonight.nvim) | Colorscheme (dark) |
| [kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim) | Colorscheme (light/retro) |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Syntax highlighting |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | LSP configuration |
| [mason.nvim](https://github.com/williamboman/mason.nvim) | LSP/Formatter/Linter installer |
| [blink.cmp](https://github.com/saghen/blink.cmp) | Autocompletion |
| [blink-pairs](https://github.com/saghen/blink.pairs) | Auto-pairs |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Formatter |
| [nvim-lint](https://github.com/mfussenegger/nvim-lint) | Linter |
| [fzf-lua](https://github.com/ibhagwan/fzf-lua) | Fuzzy finder |
| [nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua) | File explorer |
| [bufferline.nvim](https://github.com/akinsho/bufferline.nvim) | Tab/buffer line |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | Status line |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | Keybinding hints |
| [alpha-nvim](https://github.com/goolord/alpha-nvim) | Dashboard |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Git signs in gutter |
| [lazygit.nvim](https://github.com/kdheepak/lazygit.nvim) | Lazygit integration |
| [diffview.nvim](https://github.com/sindrets/diffview.nvim) | Git diff browser |
| [trouble.nvim](https://github.com/folke/trouble.nvim) | Diagnostics panel |
| [todo-comments.nvim](https://github.com/folke/todo-comments.nvim) | Highlight TODO/FIXME |
| [Comment.nvim](https://github.com/numToStr/Comment.nvim) | Comment toggling |
| [substitute.nvim](https://github.com/gbprod/substitute.nvim) | Substitution operator |
| [nvim-surround](https://github.com/kylechui/nvim-surround) | Surround pairs |
| [vim-maximizer](https://github.com/szw/vim-maximizer) | Maximize split |
| [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator) | Tmux pane navigation |
| [dressing.nvim](https://github.com/stevearc/dressing.nvim) | Better UI for vim.ui |
| [indent-blankline.nvim](https://github.com/lukas-reineke/indent-blankline.nvim) | Indent guides |
| [guess-indent.nvim](https://github.com/nmac427/guess-indent.nvim) | Auto-detect indentation |
| [auto-session](https://github.com/rmagatti/auto-session) | Session management |
| [project.nvim](https://github.com/ahmedkhalf/project.nvim) | Project management |

---

## Lazygit Integration

Press `<leader>gg` to toggle lazygit in a floating window. Files opened from lazygit
will use the existing Neovim instance (configured via `nvim-remote`).

Lazygit config: `~/.config/lazygit/config.yml`

## Requirements

- Neovim ≥ 0.10
- [lazygit](https://github.com/jesseduffield/lazygit) (`brew install lazygit`)
- [fzf](https://github.com/junegunn/fzf) (`brew install fzf`)
- A [Nerd Font](https://www.nerdfonts.com/) for icons
