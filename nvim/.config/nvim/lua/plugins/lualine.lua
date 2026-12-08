return {
    "nvim-lualine/lualine.nvim",
    dependencies = {
        "nvim-tree/nvim-web-devicons",
    },
    config = function()
        local in_rex = vim.env.REX_BLOCK ~= nil

        -- Inside Rex, build the bar from the 16 ANSI colors so it follows the
        -- Rex theme. Light and dark use different greys so the bar stays filled.
        local function rex_theme()
            local light = vim.o.background == "light"
            local text = light and 15 or 0 -- text on a colored block
            local b = { fg = 15, bg = 8 }
            local c = light and { fg = 0, bg = 7 } or { fg = 7, bg = 0 }
            local function mode(color)
                return { a = { fg = text, bg = color, gui = "bold" }, b = b, c = c }
            end
            return {
                normal = mode(4), insert = mode(2), visual = mode(5),
                replace = mode(1), command = mode(3),
                inactive = { a = { fg = 8, bg = c.bg }, b = { fg = 8, bg = c.bg }, c = { fg = 8, bg = c.bg } },
            }
        end

        local config = {
            options = {
                -- Use web devicons if you have a nerdfont installed
                icons_enabled = true,
                theme = in_rex and rex_theme() or "dracula",
                -- Separate components of lua line with chevrons
                component_separators = { left = "", right = "" },
                -- Separate sections with solid triangles
                section_separators = { left = "", right = "" },
                -- disable the status line and winbar
                disabled_filetypes = {
                    statusline = {},
                    winbar = {},
                },
                -- Don't focus lualine on NvimTree
                ignore_focus = { "NvimTree" },
                -- Always divide lualine in the middle
                always_divide_middle = true,
                -- Disable global status
                globalstatus = false,
                -- Refresh every 1000 miliseconds
                refresh = {
                    statusline = 1000,
                    tabline = 1000,
                    winbar = 1000,
                },
            },
            -- Setup what each lualine section will contain
            -- sections start at a on the left and go to z on the right
            sections = {
                -- display the current mode in section a
                lualine_a = { "mode" },
                -- display the current git branch, git differences, and any code diagnostics in section b
                lualine_b = { "branch", "diff", "diagnostics" },
                -- display the filename in section c
                lualine_c = {{ "filename", path = 1 }},
                -- display the file encoding type, os, and filetype in section x
                lualine_x = { "encoding", "fileformat", "filetype" },
                -- display where you are at in the file in section y
                lualine_y = { "progress" },
                -- display exact location of the cursor in section z
                lualine_z = { "location" },
            },
            -- Setup what each section will contain in inactive buffers
            inactive_sections = {
                -- display nothing in sections a and b
                lualine_a = {},
                lualine_b = {},
                -- display the file name in section c
                lualine_c = {{ "filename", path = 1 }},
                -- display the exact location of the cursor in section x
                lualine_x = { "location" },
                -- display nothing in sections y and z
                lualine_y = {},
                lualine_z = {},
            },
            -- Use default values for tabline, winbar, inactive winbar and extensions
            tabline = {},
            winbar = {},
            inactive_winbar = {},
            extensions = { "quickfix", "man", "fugitive" },
        }
        require("lualine").setup(config)

        -- Rebuild the bar when Rex switches between light and dark.
        if in_rex then
            vim.api.nvim_create_autocmd("OptionSet", {
                pattern = "background",
                callback = function()
                    config.options.theme = rex_theme()
                    require("lualine").setup(config)
                end,
            })
        end
    end,
}
