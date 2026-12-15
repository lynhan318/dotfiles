return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local lint = require("lint")

    -- `bun lint` (Bun >= 1.4.3) reads eslint.config.js / .oxlintrc.json (Bun's
    -- recommended rules without one) and prints ESLint's JSON, so the eslint parser
    -- reads it. It finds the config from the absolute --stdin-filename, so it runs
    -- from a cwd without a package.json: there `bun lint` would run a "lint" script.
    local eslint = require("lint.linters.eslint")
    lint.linters.bun_lint = {
      cmd = "bun",
      args = {
        "lint",
        "--format",
        "json",
        "--no-warn-ignored",
        "--stdin",
        "--stdin-filename",
        function()
          return vim.api.nvim_buf_get_name(0)
        end,
      },
      stdin = true,
      stream = "stdout",
      ignore_exitcode = true,
      cwd = vim.fn.stdpath("cache"),
      parser = function(output, bufnr, cwd)
        local diagnostics = eslint.parser(output, bufnr, cwd)
        for _, d in ipairs(diagnostics) do
          d.source = "bun lint"
        end
        return diagnostics
      end,
    }

    lint.linters_by_ft = {
      javascript = { "bun_lint" },
      typescript = { "bun_lint" },
      typescriptreact = { "bun_lint" },
      javascriptreact = { "bun_lint" },
      css = { "oxlint" },
      json = { "oxlint" },
      -- bun lint runs eslint-plugin-svelte's rules in JavaScript and starts a fresh
      -- TypeScript program per run (~7s a file); eslint_d keeps it warm.
      svelte = { "eslint_d" },
      -- rust: clippy runs through rust-analyzer (`check.command = "clippy"`),
      -- a second cargo process here would fight it for the target-dir lock.
      zig = { "zlint" },
    }

    vim.api.nvim_create_autocmd({ "BufWritePost" }, {
      callback = function()
        require("lint").try_lint()
      end,
    })
  end,
}
