return {
  "Vigemus/iron.nvim",
  keys = {
    -- Send Visual Selection (Отправить выделенное)
    {
      "<leader>cr",
      function()
        require("iron.core").visual_send()
      end,
      mode = { "v" },
      desc = "Send Visual to REPL",
    },
    -- Send Current Line (Отправить строку)
    {
      "<leader>cr",
      function()
        require("iron.core").send_line()
      end,
      mode = { "n" },
      desc = "Send Line to REPL",
    },
    -- Toggle REPL (Показать/Скрыть окно без потери данных)
    -- core.repl_toggle_handler не существует; IronRepl -> core.repl_for,
    -- а config.visibility по умолчанию iron.visibility.toggle
    {
      "<leader>rs",
      function()
        vim.cmd("IronRepl")
      end,
      mode = { "n" },
      desc = "Toggle REPL",
    },
    -- Restart REPL (Убить процесс и начать заново)
    {
      "<leader>rr",
      function()
        require("iron.core").repl_restart()
      end,
      mode = { "n" },
      desc = "Restart REPL",
    },
    -- Focus REPL (Переключить фокус туда-сюда)
    -- В буфере репла filetype == "iron" (config.repl_filetype), поэтому
    -- focus_on("iron") пытался бы создать новый репл и падал.
    {
      "<leader>rf",
      function()
        if vim.bo.filetype == "iron" then
          vim.cmd("wincmd p")
        else
          require("iron.core").focus_on(vim.bo.filetype)
        end
      end,
      mode = { "n" },
      desc = "Focus/unfocus REPL",
    },
  },
  config = function()
    local iron = require("iron.core")
    local view = require("iron.view")

    iron.setup({
      config = {
        -- scratch_repl = false значит, что при закрытии окна процесс НЕ убивается.
        -- Окно просто скрывается. Чтобы вернуть его, нажми <leader>rs
        scratch_repl = false,

        -- Открывать справа вертикально, занимая 40% ширины
        repl_open_cmd = view.split.vertical.botright(0.40),

        -- setup() копирует в config только ключи из opts.config,
        -- на верхнем уровне этот флаг молча игнорировался
        ignore_blank_lines = true,

        repl_definition = {
          python = {
            command = { "uv", "run", "--with", "ipython", "ipython", "--no-autoindent" },
            format = require("iron.fts.common").bracketed_paste_python,
          },
        },
      },
      -- highlight читается из верхнего уровня (core.lua:793)
      highlight = {
        italic = true,
      },
    })
  end,
}
