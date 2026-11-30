-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local set = vim.keymap.set

-- Delete current buffer and switch to previous one
set("n", "<C-x>", "<cmd>bp | bd #<CR>", { desc = "Delete Current Buffer and Switch" })

-- Insert a "Sponsored by:" line for Netgate below the cursor using
-- <leader>is (Insert Sponsor)
set("n", "<leader>is", function()
  local lnum = vim.fn.line(".")
  vim.fn.append(lnum, 'Sponsored by:\tRubicon Communications, LLC ("Netgate")')
  vim.api.nvim_win_set_cursor(0, { lnum + 1, 0 })
end, { desc = "Insert Netgate Sponsor Line" })
