-- Inside Rex, follow the Rex theme: turn off truecolor and draw only with the
-- 16 ANSI colors, so nvim uses whatever palette Rex is showing (light or dark)
-- and changes the moment the Rex theme changes. Everywhere else, Catppuccin.
local in_rex = vim.env.REX_BLOCK ~= nil

-- Nearest ANSI color (1-6) for a #rrggbb color, or nil for greys.
local function ansi_hue(rgb)
  local band, rshift = bit.band, bit.rshift
  local r = band(rshift(rgb, 16), 255) / 255
  local g = band(rshift(rgb, 8), 255) / 255
  local b = band(rgb, 255) / 255
  local max, min = math.max(r, g, b), math.min(r, g, b)
  local d = max - min
  if max == 0 or d / max < 0.25 or d < 0.12 then return nil end -- grey-ish
  local h
  if max == r then h = ((g - b) / d) % 6
  elseif max == g then h = (b - r) / d + 2
  else h = (r - g) / d + 4 end
  h = h * 60
  if h < 20 or h >= 330 then return 1 end -- red
  if h < 75 then return 3 end -- orange / yellow
  if h < 165 then return 2 end -- green
  if h < 195 then return 6 end -- cyan
  if h < 265 then return 4 end -- blue
  return 5 -- magenta / purple
end

local attrs = { "bold", "italic", "underline", "undercurl", "strikethrough", "reverse" }

-- Plugins (neo-tree, devicons, mason, fzf-lua, jupynvim, ...) define colors in
-- hex or in the fixed 256-color range, which the Rex palette can't reach.
-- Remap every such group to the nearest ANSI color.
local function ansify()
  for name, h in pairs(vim.api.nvim_get_hl(0, {})) do
    if not h.link then
      local fg_ok = h.ctermfg == nil or h.ctermfg < 16
      local bg_ok = h.ctermbg == nil or h.ctermbg < 16
      local needs = (h.fg and h.ctermfg == nil) or (h.bg and h.ctermbg == nil) or not fg_ok or not bg_ok
      if needs then
        local new = vim.deepcopy(h)
        new.default = nil
        if h.fg and (h.ctermfg == nil or h.ctermfg > 15) then
          new.ctermfg = ansi_hue(h.fg) or 8 -- greys become the theme's dim grey
        end
        if h.bg and (h.ctermbg == nil or h.ctermbg > 15) then
          new.ctermbg = ansi_hue(h.bg) -- grey backgrounds become transparent
        end
        if new.cterm == nil then
          new.cterm = {}
          for _, a in ipairs(attrs) do if h[a] then new.cterm[a] = true end end
        end
        pcall(vim.api.nvim_set_hl, 0, name, new)
      end
    end
  end
end

local function rex_overrides()
  local hl = vim.api.nvim_set_hl
  -- Keep the terminal background; avoid colors that depend on light vs dark.
  hl(0, "Normal", { ctermbg = "none" })
  hl(0, "NormalNC", { ctermbg = "none" })
  hl(0, "NormalFloat", { ctermbg = "none" })
  hl(0, "FloatBorder", { ctermfg = 8, ctermbg = "none" })
  hl(0, "SignColumn", { ctermbg = "none" })
  hl(0, "LineNr", { ctermfg = 8, ctermbg = "none" })
  hl(0, "CursorLineNr", { ctermfg = 3, bold = true, cterm = { bold = true } })
  hl(0, "Comment", { ctermfg = 8, italic = true, cterm = { italic = true } })
  hl(0, "WinSeparator", { ctermfg = 8, ctermbg = "none" })
  hl(0, "Pmenu", { ctermfg = "none", ctermbg = "none" })
  hl(0, "PmenuSel", { reverse = true, cterm = { reverse = true } })
  hl(0, "Visual", { reverse = true, cterm = { reverse = true } })
  hl(0, "Folded", { ctermfg = 8, ctermbg = "none" })
  hl(0, "FoldColumn", { ctermfg = 8, ctermbg = "none" })
  hl(0, "ColorColumn", { reverse = true, cterm = { reverse = true } })
  hl(0, "StatusLine", { reverse = true, bold = true, cterm = { reverse = true, bold = true } })
  hl(0, "StatusLineNC", { ctermfg = 8, ctermbg = "none" })
  hl(0, "VertSplit", { ctermfg = 8, ctermbg = "none" })
  hl(0, "TabLine", { ctermfg = 8, ctermbg = "none" })
  hl(0, "TabLineFill", { ctermbg = "none" })
  hl(0, "TabLineSel", { bold = true, cterm = { bold = true } })
  hl(0, "SpellCap", { undercurl = true, cterm = { undercurl = true } })
  -- neo-tree
  hl(0, "NeoTreeDirectoryIcon", { ctermfg = 4 })
  hl(0, "NeoTreeDotfile", { ctermfg = 8 })
  hl(0, "NeoTreeModified", { ctermfg = 3 })
  hl(0, "NeoTreeGitAdded", { ctermfg = 2 })
  hl(0, "NeoTreeGitDeleted", { ctermfg = 1 })
  hl(0, "NeoTreeGitModified", { ctermfg = 3 })
  hl(0, "NeoTreeGitConflict", { ctermfg = 1, bold = true, italic = true, cterm = { bold = true, italic = true } })
  hl(0, "NeoTreeGitUntracked", { ctermfg = 5, italic = true, cterm = { italic = true } })
end

return {
  {
    "jeffkreeftmeijer/vim-dim",
    enabled = in_rex,
    lazy = false,
    priority = 1000,
    config = function()
      vim.opt.termguicolors = false

      local group = vim.api.nvim_create_augroup("RexTheme", { clear = true })
      local function apply()
        rex_overrides()
        ansify()
      end
      -- ColorScheme also fires when 'background' flips light/dark.
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        callback = function() apply(); vim.schedule(apply) end,
      })
      -- Plugins that load later (or per filetype) define their own colors.
      vim.api.nvim_create_autocmd({ "VimEnter", "FileType", "LspAttach", "User" }, {
        group = group,
        callback = function() vim.schedule(ansify) end,
      })

      vim.cmd.colorscheme("dim")
    end,
  },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    enabled = not in_rex,
    priority = 1000, -- Load before other plugins
    config = function()
      require("catppuccin").setup({
        flavour = "mocha",
        transparent_background = true,
        background = { light = "latte", dark = "mocha" },
        integrations = {
          cmp = true,
          gitsigns = true,
          nvimtree = true,
          treesitter = true,
          telescope = true,
          notify = true,
          mini = { enabled = true, indentscope_color = "" },
        },
      })
      vim.cmd.colorscheme("catppuccin")

      -- Transparent UI
      local hl = vim.api.nvim_set_hl
      for _, group in ipairs({
        "Normal", "NormalNC", "NormalFloat", "SignColumn", "MsgArea",
        "LineNr", "FoldColumn", "VertSplit", "Pmenu", "PmenuSbar", "FloatBorder",
      }) do
        hl(0, group, { bg = "none" })
      end
      hl(0, "PmenuSel", { bg = "#3b4261" })
      hl(0, "PmenuThumb", { bg = "#555555" })
    end,
  },
}
