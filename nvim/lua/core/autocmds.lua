local augroup = vim.api.nvim_create_augroup -- Create/get autocommand group
local autocmd = vim.api.nvim_create_autocmd -- Create autocommand

-- Highlight on yank (vim.hl.on_yank is deprecated since 0.13)
autocmd("TextYankPost", {
  group = augroup("YankHighlight", { clear = true }),
  callback = function()
    vim.hl.hl_op { higroup = "IncSearch", timeout = 1000 }
  end,
})

-- Don't auto commenting new lines. No `pattern`: 0.13 rejects an empty one.
autocmd("BufEnter", {
  group = augroup("NoAutoComment", { clear = true }),
  command = "set fo-=c fo-=r fo-=o",
})
