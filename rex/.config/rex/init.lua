-- Rex config migrated from ~/.tmux.conf (prefix ctrl+a) and ~/.config/ghostty/config.ghostty

-- tmux: send-prefix
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- tmux: splits
rex.bind("ctrl+a>\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })

-- tmux: reload config
rex.bind("ctrl+a>r", "client.config.reload")

-- tmux: new window
rex.bind("ctrl+a>c", "client.tab.new")

-- tmux: repeatable bindings (bind -r), as plain sequences
rex.bind("ctrl+a>j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+a>k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+a>h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+a>l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("ctrl+a>m", "pane.zoom")

-- tmux: repeat mode (ctrl+a ctrl+r enters; enter or escape leaves)
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/m", "pane.zoom")

-- Smart pane switching with awareness of Vim splits, a la vim-tmux-navigator.
-- When the focused terminal is running Vim, ctrl+hjkl falls through to it
-- (nvim moves between its own splits and calls `rex focus` at the edge, see
-- nvim/after/plugin/rex.lua). Otherwise Rex moves focus to the neighboring pane.
local terminal = "com.superlogical.terminal"

-- Same set as tmux's is_vim regex: g?(view|n?vim?x?)(diff)?
local function is_vim_name(name)
  name = (name or ""):match("[^/]*$"):gsub("^g", ""):gsub("diff$", "")
  return name == "view" or name:match("^n?vim?x?$") ~= nil
end

local function is_vim(block_id)
  if not block_id then return false end
  local ok, p = pcall(rex.block.call, terminal, "process", { block_id = block_id })
  local fg = ok and p and p.foreground
  if not fg then return false end
  return is_vim_name(fg.argv0) or is_vim_name(fg.name)
end

local function navigate(direction)
  return function(ctx)
    if is_vim(ctx.block_id) then return false end -- send the key to Vim
    rex.session.focus_direction{ direction = direction }
    return true
  end
end

rex.bind("ctrl+h", navigate("left"))
rex.bind("ctrl+j", navigate("down"))
rex.bind("ctrl+k", navigate("up"))
rex.bind("ctrl+l", navigate("right"))

-- tmux default bindings under the prefix that weren't migrated above.
-- Keys are matched without shift applied: shift+7 is &, shift+4 is $.
local leader = "ctrl+a>"
rex.bind(leader .. "z", "pane.zoom")
rex.bind(leader .. "x", "pane.close")
rex.bind(leader .. "o", "pane.focus_next")
rex.bind(leader .. "n", "client.tab.next")
rex.bind(leader .. "p", "client.tab.previous")
rex.bind(leader .. ",", "client.tab.rename")
rex.bind(leader .. "shift+7", "client.tab.close") -- &
rex.bind(leader .. "s", "session.switch")
rex.bind(leader .. "shift+4", "session.rename") -- $
-- prefix 1-9 goes to that tab of the *current* session, like tmux.
-- (client.tab.goto counts tabs across every session in the client, so in the
-- second session its tabs would start at 3, 4, ...)
-- The app decides which tab is shown (server-side session.focus_window doesn't
-- move it), so queue the app's own session.select with the window to show.
rex.action{
  name  = "goto_session_tab",
  title = "Go to Tab in Session",
  keywords = "tab window select number index jump session",
  args  = { index = "integer" },
  run   = function(ctx, args)
    local s, err = rex.session.view{}
    if err ~= nil then error(err, 0) end
    local w = (s.windows or {})[args.index or 1]
    if not w then return end -- no such tab: do nothing
    rex.client.queue("session.select", { session_id = s.session_id, window_id = w.window_id })
  end,
}
for i = 1, 9 do -- tmux base-index 1
  rex.bind(leader .. i, "goto_session_tab", { index = i })
end

-- tmux copy mode (prefix [): Rex's native copy mode, vi keys and scrollback.
-- v / V / ctrl+v select, y yanks, / searches, q or esc leaves.
rex.bind(leader .. "[", "pane.copy_mode.enter")

-- tmux-style: new session (prefix C, next to prefix c for new tab)
rex.bind(leader .. "shift+c", "session.new")

-- Herdr-style Files panel: toggle a file tree on the right of the current tab,
-- rooted at the focused terminal's directory. (prefix e)
rex.action{
  name  = "toggle_files",
  title = "Toggle Files Panel",
  keywords = "files tree explorer sidebar",
  run   = function(ctx)
    local fs = "com.superlogical.fs.fs"
    local s, err = rex.session.view{}
    if err ~= nil then error(err, 0) end

    -- Find the window holding the focused pane.
    local win
    for _, w in ipairs(s.windows or {}) do
      for _, layer in ipairs(w.layers or {}) do
        for _, b in ipairs(layer.blocks or {}) do
          if b.block_id == ctx.block_id then win = w end
        end
      end
    end
    win = win or s.windows[1]

    -- Already open in this tab: close it.
    for _, layer in ipairs(win.layers or {}) do
      for _, b in ipairs(layer.blocks or {}) do
        if b.flavor == fs then
          rex.call("block.close", { session_id = s.session_id, block_id = b.block_id })
          return
        end
      end
    end

    -- Root it at the focused terminal's current directory.
    local dir = "~"
    local ok, p = pcall(rex.block.call, "com.superlogical.terminal", "process", { block_id = ctx.block_id })
    if ok and p then dir = (p.foreground and p.foreground.cwd) or dir end

    -- Split the whole tab (its root), so the panel spans the full height.
    local root = win.layers[1].layout
    local r, e = rex.session.new_split{
      anchor_id = (root.split and root.split.split_id) or root.block_id,
      direction = "horizontal",
      side      = "after",
      ratio     = 0.78,
      layout    = rex.layout.block{ flavor = fs, label = "Files", options = { working_dir = dir } },
    }
    if e ~= nil then error(e, 0) end

    -- The app's autobalance evens out new splits right after this returns, so
    -- set the panel to ~22% width a moment later, from a detached command.
    local args = rex.json.encode{
      session_id      = s.session_id,
      direction       = "horizontal",
      before_block_id = ctx.block_id,
      after_block_id  = r.block_ids[1],
      ratio           = 0.78,
    }
    local rex_bin = os.getenv("HOME")
      .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
    rex.exec.start({ "/bin/sh", "-c", 'sleep 0.4; exec "$0" api call session.resize_pane "$1"', rex_bin, args },
      { detach = true })
  end,
}
rex.bind(leader .. "e", "toggle_files")
