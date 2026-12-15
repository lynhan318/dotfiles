-- herdr-nvim (github.com/ChmaraX/herdr-nvim), nvim half: code annotations and
-- file:line references sent to agents in the herdr workspace. The herdr half
-- (sidebar on prefix+e, picker on prefix+o) is in ~/.dotfiles/herdr/config.toml.
--
-- Default keys (prefix <leader>a): ac comment, al list, as send, aS submit,
-- ai ref. Replaces the old custom herdr_claude module; <leader>cc in visual
-- mode is kept as an alias for ref so the old habit still works.
return {
    {
        "ChmaraX/herdr-nvim",
        event = "VeryLazy",
        opts = {},
        keys = {
            {
                "<leader>cc",
                function()
                    require("herdr-nvim").ref_selection()
                end,
                mode = "x",
                desc = "Reference selection at the agent's cursor (herdr)",
            },
        },
    },
}
