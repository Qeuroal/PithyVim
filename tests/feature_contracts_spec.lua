---@module "luassert"

describe("TeX PDF viewers", function()
  local function with_platform(platform, run)
    local has = vim.fn.has
    local saved = {}
    for _, name in ipairs({
      "vimtex_quickfix_mode",
      "tex_conceal",
      "tex_flavor",
      "vimtex_view_method",
      "vimtex_view_skim_sync",
      "vimtex_view_skim_activate",
      "vimtex_view_automatic",
      "vimtex_complete_enabled",
      "vimtex_imaps_enabled",
      "vimtex_syntax_conceal",
      "vimtex_quickfix_ignore_filters",
    }) do
      saved[name] = { value = vim.g[name] }
    end

    local ok, err = xpcall(function()
      vim.fn.has = function(feature)
        return feature == platform and 1 or 0
      end
      vim.g.vimtex_view_method = nil
      vim.g.vimtex_view_skim_sync = nil
      vim.g.vimtex_view_skim_activate = nil
      for _, spec in ipairs(require("pithyvim.plugins.extras.lang.tex")) do
        if spec[1] == "lervag/vimtex" then
          spec.init()
          run()
          return
        end
      end
      error("VimTeX spec not found")
    end, debug.traceback)

    vim.fn.has = has
    for name, previous in pairs(saved) do
      vim.g[name] = previous.value
    end
    if not ok then error(err) end
  end

  it("keeps Skim synchronization on macOS", function()
    with_platform("mac", function()
      assert.are.equal("skim", vim.g.vimtex_view_method)
      assert.are.equal(1, vim.g.vimtex_view_skim_sync)
      assert.are.equal(0, vim.g.vimtex_view_skim_activate)
    end)
  end)

  it("uses Zathura without Skim options on Linux", function()
    with_platform("linux", function()
      assert.are.equal("zathura", vim.g.vimtex_view_method)
      assert.is_nil(vim.g.vimtex_view_skim_sync)
      assert.is_nil(vim.g.vimtex_view_skim_activate)
    end)
  end)

  it("leaves the VimTeX viewer default on other platforms", function()
    with_platform("win32", function()
      assert.is_nil(vim.g.vimtex_view_method)
      assert.is_nil(vim.g.vimtex_view_skim_sync)
      assert.is_nil(vim.g.vimtex_view_skim_activate)
    end)
  end)
end)

local function read(path)
  local file = assert(io.open(path, "r"))
  local content = file:read("*a")
  file:close()
  return content
end

local function contains(path, values)
  local content = read(path)
  for _, value in ipairs(values) do
    assert.is_not_nil(content:find(value, 1, true), path .. " is missing: " .. value)
  end
end

describe("custom feature contracts", function()
  it("keeps custom editor defaults", function()
    contains("lua/pithyvim/config/options.lua", {
      "vim.g.autoformat = false",
      "opt.autoread = true",
      "opt.foldmarker = \"{{{>,<}}}\"",
      "opt.foldmethod = \"indent\"",
      "opt.foldenable = false",
      "opt.scrolloff = 1",
      "opt.shiftwidth = 0",
      "opt.tabstop = 4",
      "opt.softtabstop = -1",
      "opt.mouse = \"\"",
      "opt.wrap = true",
      "opt.linebreak = false",
      "opt.virtualedit = { \"block\", \"onemore\" }",
      "pcall(vim.diagnostic.enable, false)",
      "algorithm:patience",
      "indent-heuristic",
    })
  end)

  it("keeps text autocmds and commands", function()
    contains("lua/pithyvim/config/autocmds.lua", { "vim.opt_local.spell = false" })
    contains("lua/pithyvim/config/commands.lua", {
      "CamelToSnake",
      "SnakeToCamel",
      "HalfwidthPunctuation",
      "FullwidthPunctuation",
      "HalfwidthFormat",
      "and not joins_identifier",
      "local protected = protected_columns(text)",
      'local space_after = ",.?!:;"',
      "needs_space(character, characters[index - 1], characters[index + 1])",
      'range = true, desc = "Convert fullwidth punctuation and digits on selected lines"',
    })
  end)

  it("converts punctuation line by line within the requested range", function()
    local script = vim.fn.tempname() .. ".lua"
    vim.fn.writefile(vim.split([=[
      dofile("lua/pithyvim/config/commands.lua")
      local input = {
        "```text",
        "Hello,world! 你好，世界！",
        "中文.txt,/tmp",
        "- [ ]",
        [[C:\temp\note.txt,d:/]],
        "```",
      }
      local function check(command, prose, filename, windows_paths)
        vim.api.nvim_buf_set_lines(0, 0, -1, false, input)
        vim.cmd("2,5" .. command)
        local expected = { "```text", prose, filename, "- [ ]", windows_paths, "```" }
        local actual = vim.api.nvim_buf_get_lines(0, 0, -1, false)
        assert(vim.deep_equal(expected, actual), vim.inspect(actual))
      end
      check("FullwidthPunctuation", "Hello，world！你好，世界！", "中文.txt，/tmp", [[C:\temp\note.txt，d:/]])
      check("HalfwidthFormat", "Hello, world! 你好，世界！", "中文.txt, /tmp", [[C:\temp\note.txt, d:/]])
      check("HalfwidthPunctuation", "Hello,world! 你好, 世界!", "中文.txt,/tmp", [[C:\temp\note.txt,d:/]])
      vim.fn.setline(1, "１２．５０ １．5 ６：３０ ４，０００ ０１２３４５６７８９ Ａ")
      vim.cmd("1HalfwidthPunctuation")
      assert(vim.fn.getline(1) == "12.50 1.5 6:30 4,000 0123456789 Ａ")
    ]=], "\n"), script)
    local result = vim.system({ vim.v.progpath, "--clean", "--headless", "-n", "-l", script }, { text = true }):wait()
    vim.fn.delete(script)
    assert.are.equal(0, result.code, result.stderr)
  end)

  it("keeps the custom colorscheme registry", function()
    local colors = require("pithyvim.config.colorscheme")
    assert.are.equal("catppuccin", colors.default)
    assert.is_table(colors.schemes.catppuccin)
    assert.is_nil(colors.schemes.catppuccin.setup)

    local catppuccin
    for _, spec in ipairs(require("pithyvim.plugins.colorscheme")) do
      if spec.name == "catppuccin" then
        catppuccin = spec
        break
      end
    end
    assert.is_not_nil(catppuccin)
    assert.are.equal("macchiato", catppuccin.opts.flavour)
    contains("lua/pithyvim/config/init.lua", { 'return require("catppuccin").load()' })
    contains("lua/pithyvim/plugins/colorscheme.lua", { "priority = 10000" })
  end)

  it("keeps custom utility helpers", function()
    local util = require("pithyvim.util")
    assert.is_true(util.is_directory("lua"))
    assert.is_false(util.is_directory("lua/pithyvim/not-a-directory"))
    assert.is_string(util.join_paths("lua", "pithyvim"))
    assert.is_string(get_cache_dir())
  end)

  it("keeps global keymap contracts", function()
    contains("lua/pithyvim/config/keymaps.lua", {
      "<leader>ll",
      "<leader>le",
      'map("n", "<leader>sL", function() PithyVim.news.changelog() end',
      "<leader>fy",
      "<leader>fY",
      "<leader>cE",
      "<leader>xw",
      "<leader>qw",
      "<leader>tz",
      "<leader>tc",
      "Snacks.toggle.scroll():map(\"<leader>uS\")",
    })
  end)

  it("keeps pane navigation and colorizer configuration", function()
    contains("lua/pithyvim/plugins/config/pane_navigation.lua", {
      "disable_when_zoomed = true",
      "NvimTmuxNavigateLeft",
      "NvimTmuxNavigateLastActive",
      "NvimTmuxNavigateNext",
    })
    local opts = require("pithyvim.plugins.config.colorizer").opts()
    assert.is_true(opts.user_default_options.css)
    assert.is_true(opts.user_default_options.css_fn)
    assert.is_true(opts.user_default_options.always_update)
  end)

  it("keeps core UI behavior", function()
    contains("lua/pithyvim/plugins/ui.lua", {
      "sort_by = function",
      "i_ctrl_c",
      "n_ctrl_c",
      "scroll = { enabled = false }",
      "mbbill/undotree",
      "<leader>uu",
    })
    contains("lua/pithyvim/plugins/editor.lua", {
      "alexghergh/nvim-tmux-navigation",
      "NvChad/nvim-colorizer.lua",
      "<leader>j",
      "<leader>J",
      "auto_preview = false",
    })
  end)

  it("keeps colorscheme plugin behavior", function()
    contains("lua/pithyvim/plugins/colorscheme.lua", {
      'flavour = "macchiato"',
      "custom_highlights = function(colors)",
      "WinSeparator = { fg = colors.blue, bg = \"NONE\" }",
    })
  end)

  it("keeps project tooling contracts", function()
    contains("Makefile", { "l local:", "t test:", "gm gitmerge:" })
    contains("scripts/test", { "set -euo pipefail", "cd \"$root\"", "exec nvim -l tests/minit.lua" })
    contains("vim.toml", { "[selene]", "[vim]", "[describe]", "[it]" })
    contains("stylua.toml", {
      'line_endings = "Unix"',
      'quote_style = "AutoPreferDouble"',
      'call_parentheses = "None"',
    })
  end)

  it("keeps picker and explorer contracts", function()
    local contracts = {
      ["lua/pithyvim/plugins/extras/editor/fzf.lua"] = { "<leader>fF", "<leader>ff", "<leader>sD", "<leader>sd" },
      ["lua/pithyvim/plugins/extras/editor/telescope.lua"] = { "actions.move_selection_next", "actions.cycle_history_next", "<leader>sG", "<leader>sg" },
      ["lua/pithyvim/plugins/extras/editor/snacks_picker.lua"] = { "history_forward", "<C-r><C-r>", "hidden = true", "follow = false", "<leader>'" },
      ["lua/pithyvim/plugins/extras/editor/snacks_explorer.lua"] = { "diagnostics = false", "width = 36", "position = \"left\"" },
      ["lua/pithyvim/plugins/extras/editor/neo-tree.lua"] = { "width = 32", "fuzzy_finder_mappings", "file_open_requested" },
      ["lua/pithyvim/plugins/extras/editor/align.lua"] = { "align_to_char", "align_to_string", "gaw", "gaa" },
      ["lua/pithyvim/plugins/extras/coding/mini-align.lua"] = { "nvim-mini/mini.align", '"ga"', '"gA"' },
      ["lua/pithyvim/plugins/extras/editor/render.lua"] = { "qeuroal/ansiesc.nvim", "auto_enable = true", "'log'", "'ansi'" },
    }
    for path, values in pairs(contracts) do contains(path, values) end
  end)

  it("configures distinct icons for Markdown task states", function()
    local load_spec = assert(loadfile("lua/pithyvim/plugins/extras/lang/markdown.lua"))
    setfenv(load_spec, setmetatable({ PithyVim = { on_very_lazy = function() end } }, { __index = _G }))
    local checkbox
    for _, spec in ipairs(load_spec()) do
      if spec[1] == "MeanderingProgrammer/render-markdown.nvim" then
        checkbox = spec.opts.checkbox
        break
      end
    end
    assert.is_not_nil(checkbox)
    assert.is_nil(checkbox.unchecked)
    assert.is_nil(checkbox.checked)
    local icons = {}
    for _, state in pairs(checkbox.custom) do
      assert.is_nil(icons[state.raw])
      icons[state.raw] = state.rendered
    end
    local markers = vim.tbl_keys(icons)
    table.sort(markers)
    assert.same({ "[*]", "[-]", "[/]", "[<]", "[>]", "[?]", "[~]" }, markers)
    local rendered = {}
    for _, icon in pairs(icons) do
      assert.is_nil(rendered[icon])
      rendered[icon] = true
    end
  end)

  it("keeps Lazygit's default file editor and avoids new tabs for line jumps", function()
    local editor
    for _, spec in ipairs(dofile("lua/pithyvim/plugins/ui.lua")) do
      if spec[1] == "snacks.nvim" and spec.opts.lazygit then
        editor = spec.opts.lazygit.config.os
        break
      end
    end
    assert.is_table(editor)
    assert.is_nil(editor.edit)
    assert.is_truthy(editor.editAtLine:find('--server "$NVIM" --remote {{filename}}', 1, true))
    assert.is_nil(editor.editAtLine:find("--remote-tab", 1, true))
    assert.is_truthy(editor.editAtLine:find(":{{line}}<CR>", 1, true))
  end)

  it("shows Bufferline for multiple tabs or listed buffers", function()
    local script = vim.fn.tempname() .. ".lua"
    vim.fn.writefile(vim.split([[
PithyVim = {}
package.loaded.bufferline = { setup = function() end }
for _, spec in ipairs(dofile("lua/pithyvim/plugins/ui.lua")) do
  if spec[1] == "akinsho/bufferline.nvim" then
    assert(spec.opts.options.auto_toggle_bufferline == false, "Bufferline must leave tabline visibility to PithyVim")
    spec.config(nil, spec.opts)
    break
  end
end
local function expect(value)
  assert(vim.wait(1000, function() return vim.o.showtabline == value end))
end
expect(0)
vim.cmd("tab split")
assert(#vim.fn.getbufinfo({ buflisted = 1 }) == 1)
expect(2)
vim.cmd.tabclose()
expect(0)
local buf = vim.api.nvim_create_buf(true, false)
expect(2)
vim.api.nvim_buf_delete(buf, {})
expect(0)
]], "\n", { trimempty = true }), script)
    local result = vim.system({ vim.v.progpath, "-n", "-i", "NONE", "--clean", "--headless", "-l", script },
      { text = true }):wait()
    vim.fn.delete(script)
    assert.are.equal(0, result.code, result.stderr)
  end)

  it("keeps completion and snippet contracts", function()
    contains("lua/pithyvim/plugins/extras/coding/blink.lua", { "['<C-j>']", "['<C-k>']", "['<C-y>']", "snippet_forward", "snippet_backward" })
    contains("lua/pithyvim/plugins/extras/coding/nvim-cmp.lua", { '["<C-j>"]', '["<C-k>"]', '["<C-n>"] = cmp.mapping.abort()', '["<C-l>"]' })
    contains("lua/pithyvim/plugins/extras/coding/luasnip.lua", { "snippets/from_vscode", "snippets/from_snipmate", "history = false", "exit_roots = true", "jumpable(-1)" })
    contains("lua/pithyvim/plugins/extras/coding/blink.lua", {
      "get_cwd = function(_)",
      "return vim.fn.getcwd()",
    })
  end)

  it("keeps TypeScript and linter compatibility contracts", function()
    contains("lua/pithyvim/plugins/extras/lang/typescript/init.lua", {
      'vim.g.pithyvim_ts_lsp == "tsgo"',
      'vim.g.pithyvim_ts_lsp = "tsc"',
      'extra = "lang.typescript.tsc"',
    })
    contains("lua/pithyvim/plugins/extras/lang/typescript/tsc.lua", {
      "tsgo = { enabled = false }",
      "tsc = {",
      '["js/ts"] = {',
    })
    contains("lua/pithyvim/util/plugin.lua", {
      '["pithyvim.plugins.extras.lang.typescript.tsgo"] = "pithyvim.plugins.extras.lang.typescript.tsc"',
    })
    contains("lua/pithyvim/plugins/linting.lua", {
      "local function list_prepend(dst, src)",
      "table.insert(dst, i, src[i])",
    })
  end)

  it("keeps AI safety and provider contracts", function()
    contains("lua/pithyvim/plugins/extras/ai/copilot.lua", { '["*"] = true', "should_attach", '"cookie"', '"%.env"', '"secret"', "vim.tbl_deep_extend" })
    contains("lua/pithyvim/plugins/extras/ai/sidekick.lua", { "completions limit reached", "require(\"sidekick.nes\").disable()", "if not notified" })
  end)

  it("binds Sidekick suggestion clearing in Normal mode with Esc clearing disabled", function()
    contains("lua/pithyvim/plugins/extras/ai/sidekick.lua", {
      "clear = { esc = false }",
      '"<leader>C", "<cmd>Sidekick nes clear<cr>", mode = "n"',
    })
  end)

  it("keeps Markdown, Jupyter, Python, and TeX contracts", function()
    contains("lua/pithyvim/plugins/util.lua", { "Snacks.image.setup()", "snacks.toggle({", "conceal_lines = nil", "enabled = false", "force = false", "math = { enabled = false }", "<leader>ti", "<leader>tm" })
    contains("lua/pithyvim/plugins/treesitter.lua", { "tree-sitter", "0, 26, 1", 'table.insert(opts.ensure_installed, "latex")' })
    contains("lua/pithyvim/plugins/extras/lang/markdown.lua", { "latex = { enabled = false }", "min_width = 45" })
    contains("lua/pithyvim/plugins/extras/lang/jupyter.lua", { 'filetype == "ipynb"', '%.ipynb$', 'event = { { event = "BufReadCmd", pattern = "*.ipynb" } }', 'ft = { "ipynb" }', "anti_conceal = { enabled = false }" })
    contains("lua/pithyvim/plugins/extras/lang/python.lua", { 'vim.fn.executable("python")', 'vim.fn.executable("python3")' })
    contains("lua/pithyvim/plugins/extras/lang/tex.lua", { 'vim.fn.executable("latexmk")', "vimtex_complete_enabled = 0", "vimtex_imaps_enabled = 0", "vimtex_syntax_conceal", "greek = 0", "math_bounds = 0", "math_delimiters = 0", "math_fracs = 0", "math_super_sub = 0", "math_symbols = 0" })
  end)

  it("keeps Tree-sitter, LSP, and repository contracts", function()
    contains("lua/pithyvim/plugins/lsp/init.lua", { '"<leader>cL"', 'vim.cmd("lsp restart")' })
    contains("lua/pithyvim/plugins/init.lua", { '"Qeuroal/PithyVim"', 'branch = "dev"' })
    contains("lua/pithyvim/plugins/extras/vscode.lua", { '"Qeuroal/PithyVim"' })
  end)
end)
