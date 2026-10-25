return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  build = ":TSUpdate",
  -- The main branch does NOT support lazy-loading
  lazy = false,
  dependencies = {
    "windwp/nvim-ts-autotag",
    { "nvim-treesitter/nvim-treesitter-textobjects", branch = "main", lazy = false },
  },
  config = function()
    -- Install parsers (no-op if already installed, runs async)
    require("nvim-treesitter").install({
      "bash",
      "c",
      "cpp",
      "json",
      "lua",
      "markdown",
      "prisma",
      "python",
      "rust",
      "vim",
      "yaml",
    })

    -- Returns the treesitter language for the current buffer's filetype, or nil
    -- when no parser is installed. Neovim ships no fallback for some filetypes
    -- (e.g. prisma), so calling vim.treesitter.start() blindly errors.
    local function buffer_lang()
      local ft = vim.bo.filetype
      if ft == "" then
        return nil
      end
      local lang = vim.treesitter.language.get_lang(ft) or ft
      if vim.treesitter.language.add(lang) then
        return lang
      end
      return nil
    end

    -- Enable treesitter highlighting, but only when a parser exists.
    -- Otherwise leave vim's regex syntax (or no highlighting) in place.
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "*",
      callback = function()
        local lang = buffer_lang()
        if lang then
          pcall(vim.treesitter.start, 0, lang)
        end
      end,
    })

    -- Enable treesitter-based indentation, again only with a parser.
    -- Setting indentexpr without one makes '=' / 'o' silently stop indenting.
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "*",
      callback = function()
        if buffer_lang() then
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })

    -- Textobjects: select configuration
    require("nvim-treesitter-textobjects").setup({
      select = {
        lookahead = true,
        selection_modes = {
          ["@parameter.outer"] = "v",
          ["@function.outer"] = "v",
          ["@class.outer"] = "<c-v>",
        },
        include_surrounding_whitespace = true,
      },
    })

    -- Textobjects: select keymaps (x = visual mode, o = operator-pending mode)
    local select = require("nvim-treesitter-textobjects.select")
    vim.keymap.set({ "x", "o" }, "af", function()
      select.select_textobject("@function.outer", "textobjects")
    end, { desc = "Select outer function" })
    vim.keymap.set({ "x", "o" }, "if", function()
      select.select_textobject("@function.inner", "textobjects")
    end, { desc = "Select inner function" })
    vim.keymap.set({ "x", "o" }, "ac", function()
      select.select_textobject("@class.outer", "textobjects")
    end, { desc = "Select outer class" })
    vim.keymap.set({ "x", "o" }, "ic", function()
      select.select_textobject("@class.inner", "textobjects")
    end, { desc = "Select inner class" })
    vim.keymap.set({ "x", "o" }, "as", function()
      select.select_textobject("@local.scope", "locals")
    end, { desc = "Select language scope" })
  end,
}
