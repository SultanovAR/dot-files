-- Write Russian in `nvim --clean` without breaking normal mode.
-- --clean skips init.lua and plugins, so .zshrc loads this file for it:
--   nvim --clean …  →  nvim --clean -c "luafile ~/.config/nvim/layout.lua" …
-- Works with the Russian – PC (ЙЦУКЕН) layout. Uses nothing but built-in nvim.

-- 1. Normal mode understands the Russian layout: ц = w, о = j, Ж = :, ю = . …
--    (keys sit where their Latin twins are on the keyboard)
vim.opt.langmap = table.concat({
  "ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ",
  "фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz",
  "х[", "ъ]", "Х{", "Ъ}", "ж\\;", "Ж:", "э'", 'Э"', "б\\,", "Б<", "ю.", "Ю>", "ё`", "Ё~",
}, ",")

-- 2. The : command line isn't covered by langmap, so the usual commands also
--    work typed in Russian: :ц save, :й quit, :цй save and quit, :й! quit without saving.
for ru, en in pairs({ ["ц"] = "w", ["й"] = "q", ["цй"] = "wq", ["ч"] = "x",
                      ["цф"] = "wa", ["йф"] = "qa", ["цйф"] = "wqa" }) do
  vim.keymap.set("ca", ru, function()
    return (vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == ru) and en or ru
  end, { expr = true })
end

-- 3. If macism is installed, switch the keyboard itself: Esc → English,
--    i / a / o → back to the layout you were typing in.
if vim.fn.executable("macism") == 1 then
  local english = "com.apple.keylayout.ABC"
  local typing_layout
  local function switch_to_english()
    typing_layout = vim.trim(vim.fn.system({ "macism" }))
    if typing_layout ~= english then vim.fn.system({ "macism", english }) end
  end
  vim.api.nvim_create_autocmd("InsertLeave", { callback = switch_to_english })
  vim.api.nvim_create_autocmd("InsertEnter", {
    callback = function()
      if typing_layout and typing_layout ~= english then
        vim.fn.system({ "macism", typing_layout })
      end
    end,
  })
  switch_to_english() -- nvim starts in normal mode
end
