-- Rex config
-- Reload after editing:  rex config reload
-- See what every key does: rex keymap
--
-- ⌥ is AeroSpace's, ⌘ is Rex's, plain ctrl belongs to the program in the pane.
-- Rex's own ⌘ defaults do most of the work; this file only adds what's missing.
--
--   shift+cmd+a      new agent (custom, below)
--   cmd+u            scroll history (custom, below; Rex copy mode is also shift+cmd+c)
--   cmd+k            switch session
--   cmd+.            Activity: agents by priority
--   cmd+1…9          go to tab
--   shift+cmd+[ / ]  previous / next tab
--   cmd+t            new tab
--   cmd+w            close pane (shift+cmd+t reopens it)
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

-- ── Scroll history: one key for every program ────────────────────────────────
-- Claude Code in fullscreen mode keeps its history to itself, so Rex's copy mode
-- can't see it. There, cmd+u opens Claude's own transcript (ctrl+o):
--   ctrl+u / ctrl+d half page, j / k line, g / G top / bottom, q leaves.
-- Everywhere else (shells, Claude in /tui classic) it opens Rex's copy mode:
--   vim motions, / search, v / V select, y copies, q leaves.
local TERMINAL = "com.superlogical.terminal"
rex.action{
  name = "history",
  title = "Scroll History",
  description = "Claude Code fullscreen: open its transcript. Anything else: Rex copy mode.",
  category = "Agents",
  keywords = "scroll history copy mode transcript claude",
  run = function(ctx)
    local okp, proc = pcall(rex.block.call, TERMINAL, "process", {})
    local okm, modes = pcall(rex.block.call, TERMINAL, "modes", {})
    local claude = okp and proc and proc.foreground and proc.foreground.name == "claude"
    local fullscreen = okm and modes and modes.screen == "alternate"
    if claude and fullscreen then
      rex.client.queue("pane.send_key", { key = "ctrl+o" })
    else
      rex.client.queue("pane.copy_mode.enter")
    end
  end,
}
rex.bind("cmd+u", "history")

-- ── Panes: vim directions (⌘H is macOS Hide, ⌥ is AeroSpace, so ⌃⌘) ─────────
rex.bind("ctrl+cmd+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+cmd+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+cmd+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+cmd+l", "pane.focus", { direction = "right" })
