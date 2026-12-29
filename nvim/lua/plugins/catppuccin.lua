require("catppuccin").setup({
    flavour = "mocha",
    -- Stock Catppuccin palette: colours come from
    -- https://github.com/catppuccin/palette (mirrored in palette/*.json).
    -- To switch flavour: change `flavour` above.
    highlight_overrides = {
        mocha = function(colors)
            return {
                Normal = { bg = "none" },
                NormalFloat = { bg = "none" },
                NormalNC = { bg = "none" },
                FloatBorder = { bg = "none" },
                FloatTitle = { bg = "none" },
                StatusLine = { bg = "none" },
                StatusLineNC = { bg = "none" },
                MsgArea = { bg = "none" },
                CursorLine = { bg = "none" },
                CursorLineNr = { fg = colors.text },
                LineNr = { fg = colors.overlay0 },
                VertSplit = { fg = colors.surface0 },
                WinSeparator = { fg = colors.surface0 },
                Whitespace = { fg = colors.surface0 },
                Visual = {
                    style = {},
                }
            }
        end,
        latte = function(colors)
            return {
                LineNr = { fg = colors.overlay0 },
                CursorLineNr = { fg = colors.text },
                CursorLine = { bg = colors.mantle },
                VertSplit = { fg = colors.surface0 },
                WinSeparator = { fg = colors.surface0 },
                MsgArea = { bg = colors.base },
            }
        end,
    },
    integrations = {
        blink_cmp = true,
        fzf = true,
        gitsigns = true,
        markdown = true,
        mini = { enabled = true },
        render_markdown = true,
        native_lsp = {
            enabled = true,
            underlines = {
                errors = { "undercurl" },
                hints = { "undercurl" },
                warnings = { "undercurl" },
                information = { "undercurl" },
            },
        },
        semantic_tokens = true,
        treesitter = true,
    },
})

vim.cmd.colorscheme("catppuccin")
