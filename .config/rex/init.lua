-- Rex config
-- Reload after editing:  rex config reload
-- See what every key does: rex keymap
--
-- ⌥ is AeroSpace's, ⌘ is Rex's, plain ctrl belongs to the program in the pane.
-- Rex's own ⌘ defaults do most of the work; this file only adds what's missing.
--
--   shift+cmd+a      new agent (custom, below)
--   cmd+u            copy mode (custom; also shift+cmd+c)
--   cmd+r            redraw Claude after a resize, classic mode (custom, below)
--   cmd+k            switch session
--   cmd+.            Activity: agents by priority
--   cmd+1…9          go to tab
--   shift+cmd+[ / ]  previous / next tab
--   cmd+t            new tab
--   cmd+w            close pane, then redraw the Claude it squeezed (custom, below;
--                    shift+cmd+t reopens a closed pane)
--   cmd+d            split right       shift+cmd+d      split down
--   ctrl+cmd+h/j/k/l focus pane (custom)
--   shift+cmd+enter  zoom pane
--   cmd+/            sidebar           cmd+f            find
--   cmd+p            go to anything    shift+cmd+p      command palette
--   cmd+backspace    delete line (sent to the shell)

-- ── Agents ───────────────────────────────────────────────────────────────────
-- Ask for a name, open a tab with that name in the focused pane's directory,
-- start Claude Code there. Claude runs from a shell, so quitting it leaves you
-- at a prompt in that tab.  From the CLI:  rex do new_agent name=fix-login
rex.action{
  name = "new_agent",
  title = "New Agent…",
  description = "Open a named tab in the current directory and start Claude Code in it.",
  category = "Agents",
  keywords = "claude agent new tab herdr",
  run = function(ctx, args)
    local cwd = os.getenv("HOME")
    local ok, proc = pcall(rex.block.call, "com.superlogical.terminal", "process", {})
    if ok and proc and proc.foreground and proc.foreground.cwd then
      cwd = proc.foreground.cwd
    end

    -- From the CLI with a name: open the tab already named.
    local name = args and args.name
    if name and name ~= "" then
      rex.session.new_window{
        window_label = name,
        layout = rex.layout.block{
          flavor = "com.superlogical.terminal.shell",
          options = { cwd = cwd, initial_input = "claude\r" },
        },
      }
      return
    end

    -- From the key: the new tab asks for the name itself, in the terminal font
    -- (Rex's palette prompt has no size setting). See new-agent.sh.
    -- The leading space keeps the command out of zsh history.
    rex.session.new_window{
      window_label = "new agent",
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        options = { cwd = cwd, initial_input = " ~/.config/rex/new-agent.sh\r" },
      },
    }
  end,
}
rex.bind("shift+cmd+a", "new_agent")

-- ── Copy mode: vim motions, / search, v / V select, y copies, q leaves ───────
-- Scrolls the terminal's history. Claude Code only puts its dialogue there in
-- classic mode (/tui classic); in fullscreen mode it keeps it to itself.
rex.bind("cmd+u", "pane.copy_mode.enter")

-- ── Redraw Claude after a resize (classic mode) ──────────────────────────────
-- Quits Claude, clears the mangled text and resumes the same conversation so it
-- prints at the new width. Only acts when Claude is idle. See claude-redraw.sh.
-- Takes cmd+r from Rex's "Refresh Sessions" (still in the command palette).
rex.action{
  name = "claude_redraw",
  title = "Redraw Claude",
  description = "Classic-mode Claude Code: quit and resume the conversation so it prints at the current width.",
  category = "Agents",
  keywords = "claude redraw resize resume refresh classic",
  run = function(ctx)
    local r, err = rex.exec(
      { os.getenv("HOME") .. "/.config/rex/claude-redraw.sh", ctx.block_id },
      { timeout = 25 })
    if r == nil then error(err, 0) end
  end,
}
rex.bind("cmd+r", "claude_redraw")

-- ── Close a pane, then redraw the Claude it was squeezing ────────────────────
-- cmd+w closes the focused pane as usual. Claude panes in the same tab that get
-- wider because of it redraw by themselves (same rules as cmd+r: idle, classic).
-- Closing a pane with `exit` instead of cmd+w doesn't trigger it; use cmd+r then.
local TERMINAL = "com.superlogical.terminal"
local REDRAW = os.getenv("HOME") .. "/.config/rex/claude-redraw.sh"
rex.action{
  name = "close_pane",
  title = "Close Pane",
  description = "Close the focused pane, then redraw idle classic-mode Claude panes in the tab that got wider.",
  category = "Agents",
  keywords = "close pane split claude redraw",
  run = function(ctx)
    -- Never let the redraw part stop the pane from closing.
    pcall(function()
      local focused = ctx.block_id
      local blocks = (rex.session.list_blocks{} or {}).blocks or {}
      local window
      for _, b in ipairs(blocks) do
        if b.block_id == focused then window = b.window_id end
      end
      for _, b in ipairs(blocks) do
        if window and b.window_id == window and b.block_id ~= focused
            and b.creator_name == TERMINAL then
          local p = rex.block.call(TERMINAL, "process", { block_id = b.block_id })
          local s = rex.block.call(TERMINAL, "size", { block_id = b.block_id })
          if p and p.foreground and p.foreground.name == "claude" and s and s.columns then
            rex.exec.start({ REDRAW, b.block_id, tostring(s.columns) }, { detach = true })
          end
        end
      end
    end)
    rex.client.queue("pane.close")
  end,
}
rex.bind("cmd+w", "close_pane")

-- ── Panes: vim directions (⌘H is macOS Hide, ⌥ is AeroSpace, so ⌃⌘) ─────────
rex.bind("ctrl+cmd+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+cmd+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+cmd+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+cmd+l", "pane.focus", { direction = "right" })
