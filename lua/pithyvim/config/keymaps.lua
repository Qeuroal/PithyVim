-- This file is automatically loaded by pithyvim.config.init

-- DO NOT USE `PithyVim.safe_keymap_set` IN YOUR OWN CONFIG!!
-- use `vim.keymap.set` instead
local map = PithyVim.safe_keymap_set

-- better up/down (I dont care)
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })
map({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })
-- map({ "n", "x" }, "gj", "'j'", { desc = "Down", expr = true, silent = true, noremap = false })
-- map({ "n", "x" }, "gk", "'k'", { desc = "Up", expr = true, silent = true, noremap = false })


-- -- deprecated: use nvim-tmux-navigation
-- --
-- -- Move to window using the <ctrl> hjkl keys
-- map("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window", remap = true })
-- map("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window", remap = true })
-- map("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window", remap = true })
-- map("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window", remap = true })

-- Resize window using <ctrl> arrow keys
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })

-- Move Lines
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })

-- buffers
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", "[b", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "]b", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
map("n", "<leader>`", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
map("n", "<leader>bd", function()
  Snacks.bufdelete()
end, { desc = "Delete Buffer" })
map("n", "<leader>bo", function()
  Snacks.bufdelete.other()
end, { desc = "Delete Other Buffers" })
map("n", "<leader>bi", function()
  Snacks.bufdelete.invisible()
end, { desc = "Delete Invisible Buffers" })
map("n", "<leader>bD", "<cmd>:bd<cr>", { desc = "Delete Buffer and Window" })

--{{{> Qeuroal
-- Clear search and stop snippet on escape
-- Also clear multicursors when Escape is pressed in Normal mode.
map({ "i", "n", "s" }, "<esc>", function()
  -- TODO: Remove the version check when the minimum supported Neovim version reaches 0.13.
  if vim.fn.has("nvim-0.13") == 1 and vim.api.nvim_get_mode().mode == "n" then
    local namespace = vim.api.nvim_create_namespace("nvim.multicursor")
    vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)
  end
  vim.cmd("noh")
  PithyVim.cmp.actions.snippet_stop()
  return "<esc>"
end, { expr = true, desc = "Escape, Clear Search, Stop Snippet and Clear Multicursors" })
--<}}}

--{{{> Qeuroal
map("n", "<leader>uJ", function()
  vim.cmd("tabdo windo clearjumps")
  vim.cmd("wshada!")
  vim.notify("Cleared all jumplists and overwrote ShaDa", vim.log.levels.INFO)
end, { desc = "Clear Jumps and Overwrite ShaDa" })
--<}}}

-- Clear search, diff update and redraw
-- taken from runtime/lua/_editor.lua
map(
  "n",
  "<leader>ur",
  "<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>",
  { desc = "Redraw / Clear hlsearch / Diff Update" }
)

-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next Search Result" })
map("x", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev Search Result" })
map("x", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
map("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })

-- Add undo break-points
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

--{{{> Qeuroal
-- save file
-- map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })  -- 按<c-s>后光标会向下移动一行
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr>", { desc = "Save File" })          -- 解决按<c-s>后光标会向下移动一行.
                                                                                    -- 因此将 "<cmd>w<cr><esc>" 改为 "<cmd>w<cr>".
                                                                                    -- 未来解决了这个问题将重新修改.
--<}}}

--keywordprg
map("n", "<leader>K", "<cmd>norm! K<cr>", { desc = "Keywordprg" })

-- better indenting
map("x", "<", "<gv")
map("x", ">", ">gv")

-- commenting
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Below" })
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Above" })

-- lazy
--{{{> Qeuroal: lazy group
map("n", "<leader>ll", "<cmd>Lazy<cr>", { desc = "Lazy" })
map("n", "<leader>le", "<cmd>LazyExtras<cr>", { desc = "LazyExtras" })
--<}}}

-- new file
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File" })

-- 将当前文件和所在目录的绝对路径复制到系统剪贴板
map("n", "<leader>fy", function() local path = vim.fn.expand("%:p") vim.fn.setreg("+", path) vim.notify('Copied file path: ' .. path) end, { desc = "Copy file path" })
map("n", "<leader>fY", function() local path = vim.fn.expand("%:p:h") vim.fn.setreg("+", path) vim.notify('Copied directory: ' .. path) end, { desc = "Copy directory path" })

-- 复制并打印最终 .editorconfig 规则
--{{{> Qeuroal: 逐级显示实际参与合并的 EditorConfig 文件，并在 root=true 时停止
map("n", "<leader>cE", function()
  local configs = {}
  local candidates = vim.fs.find(".editorconfig", {
    path = vim.fs.dirname(vim.api.nvim_buf_get_name(0)),
    upward = true,
    limit = math.huge,
  })

  for _, config in ipairs(candidates) do
    configs[#configs + 1] = config
    local lines = vim.fn.readfile(config)
    if vim.iter(lines):any(function(line) return line:lower():match("^%s*root%s*[=:]%s*true%s*$") end) then
      break
    end
  end

  vim.notify("Config rules: " .. vim.inspect(vim.b.editorconfig) .. "\nEditorConfig files:\n- " .. table.concat(configs, "\n- "))
end, { desc = "Show editorconfig rules" })
--<}}}

-- location list
map("n", "<leader>xl", function()
  local success, err = pcall(vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 and vim.cmd.lclose or vim.cmd.lopen)
  if not success and err then
    vim.notify(err, vim.log.levels.ERROR)
  end
end, { desc = "Location List" })

-- quickfix list
map("n", "<leader>xq", function()
  local success, err = pcall(vim.fn.getqflist({ winid = 0 }).winid ~= 0 and vim.cmd.cclose or vim.cmd.copen)
  if not success and err then
    vim.notify(err, vim.log.levels.ERROR)
  end
end, { desc = "Quickfix List" })

--{{{> Qeuroal
-- QuickfixList pop up on the far right when symbols window exists.
-- map("n", "<leader>xq", "<cmd>copen<cr>", { desc = "Quickfix List" }) -- old
-- map("n", "<leader>xq", "<cmd>belowright copen<cr>", { desc = "Quickfix List" })

-- fix an error that insert mode exists first in QuickfixList when snacks_explorer exists.
-- And QuickfixList pop up on the far right when symbols window exists.
map("n", "<leader>xw", "<cmd>belowright cw<cr>", { desc = "QuickfixList with errors" })
--<}}}

map("n", "[q", vim.cmd.cprev, { desc = "Previous Quickfix" })
map("n", "]q", vim.cmd.cnext, { desc = "Next Quickfix" })

-- formatting
map({ "n", "x" }, "<leader>cf", function()
  PithyVim.format({ force = true })
end, { desc = "Format" })

-- diagnostic
local diagnostic_goto = function(next, severity)
  return function()
    vim.diagnostic.jump({
      count = (next and 1 or -1) * vim.v.count1,
      severity = severity and vim.diagnostic.severity[severity] or nil,
      float = true,
    })
  end
end
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
map("n", "]d", diagnostic_goto(true), { desc = "Next Diagnostic" })
map("n", "[d", diagnostic_goto(false), { desc = "Prev Diagnostic" })
map("n", "]e", diagnostic_goto(true, "ERROR"), { desc = "Next Error" })
map("n", "[e", diagnostic_goto(false, "ERROR"), { desc = "Prev Error" })
map("n", "]w", diagnostic_goto(true, "WARN"), { desc = "Next Warning" })
map("n", "[w", diagnostic_goto(false, "WARN"), { desc = "Prev Warning" })

-- stylua: ignore start

-- toggle options
PithyVim.format.snacks_toggle():map("<leader>uF")
PithyVim.format.snacks_toggle(true):map("<leader>uf")
Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
Snacks.toggle.diagnostics():map("<leader>ud")
Snacks.toggle.line_number():map("<leader>ul")
Snacks.toggle.option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2, name = "Conceal Level" }):map("<leader>uc")
Snacks.toggle.option("showtabline", { off = 0, on = vim.o.showtabline > 0 and vim.o.showtabline or 2, name = "Tabline" }):map("<leader>uA")
Snacks.toggle.treesitter():map("<leader>uT")
Snacks.toggle.option("background", { off = "light", on = "dark" , name = "Dark Background" }):map("<leader>ub")
Snacks.toggle.dim():map("<leader>uD")
Snacks.toggle.animate():map("<leader>ua")
Snacks.toggle.indent():map("<leader>ug")
Snacks.toggle.scroll():map("<leader>uS")
Snacks.toggle.profiler():map("<leader>dpp")
Snacks.toggle.profiler_highlights():map("<leader>dph")

if vim.lsp.inlay_hint then
  Snacks.toggle.inlay_hints():map("<leader>uh")
end

-- lazygit
if vim.fn.executable("lazygit") == 1 then
  map("n", "<leader>gG", function() Snacks.lazygit( { cwd = PithyVim.root.git() }) end, { desc = "Lazygit (Root Dir)" })
  map("n", "<leader>gg", function() Snacks.lazygit() end, { desc = "Lazygit (cwd)" })
end

map("n", "<leader>gl", function() Snacks.picker.git_log() end, { desc = "Git Log (cwd)" })
map("n", "<leader>gB", function() Snacks.picker.git_log_line() end, { desc = "Git Blame Line" })
map("n", "<leader>gf", function() Snacks.picker.git_log_file() end, { desc = "Git Current File History" })
map("n", "<leader>gL", function() Snacks.picker.git_log({ cwd = PithyVim.root.git() }) end, { desc = "Git Log" })
map({ "n", "x" }, "<leader>gb", function() Snacks.gitbrowse() end, { desc = "Git Browse (open)" })
map({"n", "x" }, "<leader>gy", function()
  Snacks.gitbrowse({ open = function(url) vim.fn.setreg("+", url) end, notify = false })
end, { desc = "Git Browse (copy)" })

-- quit
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit All" })
map("n", "<leader>qw", "<cmd>wqa<cr>", { desc = "Save & Quit All" })

-- highlights under cursor
map("n", "<leader>ui", vim.show_pos, { desc = "Inspect Pos" })
map("n", "<leader>uI", function() vim.treesitter.inspect_tree() vim.api.nvim_input("I") end, { desc = "Inspect Tree" })

-- PithyVim Changelog
--{{{> Qeuroal
map("n", "<leader>sL", function() PithyVim.news.changelog() end, { desc = "PithyVim Changelog" })
--<}}}

-- floating terminal
map("n", "<leader>ft", function() Snacks.terminal() end, { desc = "Terminal (cwd)" })
map("n", "<leader>fT", function() Snacks.terminal(nil, { cwd = PithyVim.root() }) end, { desc = "Terminal (Root Dir)" })
map({"n","t"}, "<c-/>",function() Snacks.terminal.focus() end, { desc = "Terminal (Root Dir)" })
map({"n","t"}, "<c-_>",function() Snacks.terminal.focus() end, { desc = "which_key_ignore" })
-- map({"n","t"}, "<c-/>",function() Snacks.terminal() end, { desc = "Terminal (cwd)" })
-- map({"n","t"}, "<c-_>",function() Snacks.terminal() end, { desc = "which_key_ignore" })

-- windows
map("n", "<leader>-", "<C-W>s", { desc = "Split Window Below", remap = true })
map("n", "<leader>|", "<C-W>v", { desc = "Split Window Right", remap = true })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete Window", remap = true })
Snacks.toggle.zoom():map("<leader>wm"):map("<leader>uZ"):map("<C-W>m")
Snacks.toggle.zen():map("<leader>wz"):map("<leader>uz"):map("<C-W>z")

-- tabs
--{{{> Qeuroal
map("n", "<leader>[", "<cmd>tabprevious<cr>", { desc = "Previous Tab" })
map("n", "<leader>]", "<cmd>tabnext<cr>", { desc = "Next Tab" })
--<}}}
map("n", "<leader><tab>l", "<cmd>tablast<cr>", { desc = "Last Tab" })
map("n", "<leader><tab>o", "<cmd>tabonly<cr>", { desc = "Close Other Tabs" })
map("n", "<leader><tab>f", "<cmd>tabfirst<cr>", { desc = "First Tab" })
map("n", "<leader><tab>n", "<cmd>tabnew<cr>", { desc = "New Tab" })
map("n", "<leader><tab><tab>", "<cmd>tab split<cr>", { desc = "New Tab with Split Buffer" })
map("n", "<leader><tab>]", "<cmd>tabnext<cr>", { desc = "Next Tab" })
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", { desc = "Close Tab" })
map("n", "<leader><tab>[", "<cmd>tabprevious<cr>", { desc = "Previous Tab" })

-- cursor
-- map("i", "<C-k>", "<Up>", { desc = "cursor_up", noremap = true, silent = true } )
-- map("i", "<C-j>", "<esc>A<cr>", { desc = "cursor_down", noremap = true, silent = true } )
-- map("i", "<C-h>", "<Left>", { desc = "cursor_left", noremap = true, silent = true } )
-- map("i", "<C-l>", "<Right>", { desc = "cursor_right", noremap = true, silent = true } )

-- fold
Snacks.toggle.option("foldmethod", { name = "Marker/Expr Fold Method", on = "marker", off = "expr" }):map("<leader>tz")

-- clipboard
Snacks.toggle.option("clipboard", { name = "Clipboard Sync", on = "unnamedplus", off = "" }):map("<leader>tc")

-- lua
map({"n", "x"}, "<localleader>r", function() Snacks.debug.run() end, { desc = "Run Lua", ft = "lua" })

--{{{> Qeuroal
-- visual
map({"v"}, "gy", '"+y', { desc = "Yank to system clipboard" })
map({"n"}, "gp", '"+p', { desc = "Paste from system clipboard" })
map({"n"}, "gP", '"+P', { desc = "Paste from system clipboard" })
--<}}}

--{{{> Qeuroal
-- Visual 模式: 使用 Search 高亮组选中文字的字面匹配, 高亮后返回 Normal 模式.
map("x", "<leader>h", function()
  -- Visual marks still describe the previous selection while this callback runs.
  local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
  for i, line in ipairs(lines) do
    lines[i] = vim.fn.escape(line, "\\")
  end
  local text = table.concat(lines, "\\n")
  if text ~= "" then
    vim.fn.matchadd("Search", "\\V" .. text)
  end
  vim.cmd.normal { vim.api.nvim_replace_termcodes("<Esc>", true, false, true), bang = true }
end, { desc = "Highlight selection" })
-- Normal 模式: 清除当前窗口的匹配高亮并隐藏搜索高亮, 保留搜索内容.
map("n", "<leader>H", function()
  vim.fn.clearmatches()
  vim.cmd.nohlsearch()
end, { desc = "Clear highlights" })
--<}}}

--{{{> Qeuroal: todolist.md
vim.keymap.set("n", "<leader>T", function()
  local dir = vim.fn.expand("~/.config/pithy_scratch")
  vim.fn.mkdir(dir, "p")
  Snacks.scratch({ name = "Todo List", file = dir .. "/todolist.md", autowrite = true })
end, { desc = "Toggle Todo List" })
--<}}}
