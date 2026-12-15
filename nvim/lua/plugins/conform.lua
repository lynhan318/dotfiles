-- bun fmt first; prettierd only where bun is missing.
local web = { "bun_fmt", "prettierd", stop_after_first = true }

return {
  "stevearc/conform.nvim",
  dependencies = { "mason.nvim" },
  event = "BufWritePre",
  cmd = "ConformInfo",
  keys = {
    {
      "<leader>p",
      function()
        require("conform").format {
          timeout_ms = 5000,
          lsp_format = "fallback",
        }
      end,
      desc = "Format the current buffer",
    },
  },
  opts = {
    formatters = {
      -- `bun fmt` (Bun >= 1.4.3) prints what Prettier prints and reads .prettierrc,
      -- .editorconfig and bunfig.toml [fmt]; svelte and tailwind sorting are built in.
      -- It finds the config from the absolute --stdin-filepath, so it runs from a cwd
      -- without a package.json: there `bun fmt` would run a "fmt" script instead.
      bun_fmt = {
        command = "bun",
        args = { "fmt", "--stdin-filepath", "$FILENAME" },
        stdin = true,
        cwd = function()
          return vim.fn.stdpath "cache"
        end,
      },
    },
    formatters_by_ft = {
      lua = { "stylua" },
      go = { "gofmt" },
      svelte = { "bun_fmt", "prettier", stop_after_first = true },
      typescript = web,
      typescriptreact = web,
      javascript = web,
      javascriptreact = web,
      json = web,
      jsonc = web,
      css = web,
      scss = web,
      html = web,
      yaml = web,
      markdown = web,
      graphql = web,
      rust = { "rustfmt" },
      zig = { "zigfmt" },
      ["_"] = { "prettierd" },
    },
  },
  init = function()
    vim.o.formatexpr = "v:lua.require('conform').formatexpr()"
  end,
}
