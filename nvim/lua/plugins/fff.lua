-- fff (github.com/dmtrKovalenko/fff): file finding and grep, with frecency and
-- typo tolerance. snacks.picker still does buffers, LSP and diagnostics.
-- In the picker: <Tab> multi-select, <C-q> to quickfix, <S-Tab> grep mode.
return {
    -- No `version`: the v0.11.0 tag fails on select and lacks grep-under-cursor.
    "dmtrKovalenko/fff",
    build = function()
        -- Downloads the prebuilt binary, or falls back to cargo build.
        require("fff.download").download_or_build_binary()
    end,
    lazy = false, -- the plugin initialises itself lazily
    opts = {
        layout = {
            -- Full page. Below 130 columns fff stacks the preview on top.
            width = 1.0,
            height = 1.0,
            -- Same side as the snacks "ivy" picker's prompt.
            prompt_position = "top",
        },
    },
    keys = {
        { "<c-p>", function() require("fff").find_files() end, desc = "Find files (fff)" },
        { "<c-g>", function() require("fff").live_grep() end, desc = "Grep (fff)" },
        {
            "<c-s>",
            function() require("fff").live_grep_under_cursor() end,
            mode = { "n", "x" },
            desc = "Grep word or selection (fff)",
        },
    },
}
