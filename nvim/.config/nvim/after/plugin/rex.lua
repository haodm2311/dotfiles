-- Rex pane navigation: the nvim half of the vim-aware ctrl+hjkl in
-- ~/.config/rex/init.lua. Move between nvim splits; at the edge, hand focus to
-- the neighboring Rex pane. Only inside Rex and outside tmux, so tmux +
-- vim-tmux-navigator keep working everywhere else. Lives in after/plugin so it
-- overrides vim-tmux-navigator's default <C-h/j/k/l> maps.
if vim.env.REX_BLOCK == nil or vim.env.TMUX ~= nil then
  return
end

local function rex_navigate(wincmd, direction)
  return function()
    local win = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(wincmd)
    if vim.api.nvim_get_current_win() == win then
      vim.system({ "rex", "focus", direction })
    end
  end
end

vim.keymap.set("n", "<C-h>", rex_navigate("h", "left"), { desc = "Go to left window / Rex pane" })
vim.keymap.set("n", "<C-j>", rex_navigate("j", "down"), { desc = "Go to down window / Rex pane" })
vim.keymap.set("n", "<C-k>", rex_navigate("k", "up"), { desc = "Go to up window / Rex pane" })
vim.keymap.set("n", "<C-l>", rex_navigate("l", "right"), { desc = "Go to right window / Rex pane" })
