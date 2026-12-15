-- Keys for the built-in multiple cursors (0.13), kept where multicursor.nvim
-- had them. The native set still works: Q toggles a cursor, zq{motion} places
-- many, q= makes motions follow, gQ restores the last set.
local ns = vim.api.nvim_create_namespace "nvim.multicursor"

local function active()
    return #vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, { limit = 1 }) > 0
end

local map = vim.keymap.set

-- Add the next occurrence. "*N" first puts the search on the word (or the
-- selection) and the cursor on its start; "1Q" adds a cursor, never removes one.
map("n", "<C-n>", function()
    return active() and "1Qn" or "*N1Qn"
end, { expr = true, desc = "MC add next occurrence" })
-- remap: visual "*" is itself a default mapping.
map("x", "<C-n>", "*N1Qn", { remap = true, desc = "MC add next occurrence" })

-- Skip this match. Without cursors, <C-x> is still decrement.
map("n", "<C-x>", function()
    return active() and "n" or "<C-x>"
end, { expr = true, desc = "MC skip current match" })

map("n", "<leader>ma", "zq*", { desc = "MC cursor on every match" })
map("x", "<leader>ma", "*Nzqn", { remap = true, desc = "MC cursor on every match" })
map("x", "<leader>mv", "Q", { desc = "MC visual → cursors" })

map("n", "<Esc>", function()
    -- The built-in clear key is CTRL-L, which core/navigate.lua takes for
    -- navigation.
    vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
    vim.cmd "nohlsearch"
end, { desc = "Clear cursors and search highlight" })
