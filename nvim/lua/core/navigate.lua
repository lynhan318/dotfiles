-- <C-h/j/k/l>: move between splits, then on into herdr at Neovim's edge.
local function nav(wincmd, dir)
    local prev = vim.api.nvim_get_current_win()
    vim.cmd("wincmd " .. wincmd)
    if vim.api.nvim_get_current_win() ~= prev then
        return -- moved within Neovim
    end
    if vim.env.HERDR_PANE_ID and vim.env.HERDR_PANE_ID ~= "" then
        local herdr = vim.env.HERDR_BIN_PATH
        if herdr == nil or herdr == "" then
            herdr = "herdr"
        end
        vim.fn.system({ herdr, "pane", "focus", "--direction", dir, "--current" })
    elseif vim.env.HC_TERMINAL_ID and vim.env.HC_TERMINAL_ID ~= "" and vim.fn.executable("herdr-app") == 1 then
        -- herdr-app: the vim-nav-* mods forward ctrl+hjkl here while nvim
        -- is focused; at nvim's own edge, move the window's pane focus.
        vim.fn.jobstart({ "herdr-app", "do", "pane.go", "--direction", dir })
    end
end

for key, move in pairs { h = "left", j = "down", k = "up", l = "right" } do
    vim.keymap.set("n", "<C-" .. key .. ">", function()
        nav(key, move)
    end, { silent = true, desc = "Navigate " .. move .. " (vim/herdr)" })
end
