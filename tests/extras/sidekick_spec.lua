---@module "luassert"

require "pithyvim.config"
local snacks = require "snacks"

describe("Sidekick tmux positions", function()
  local system, picker, kinds, calls

  before_each(function()
    local specs = require "pithyvim.plugins.extras.ai.sidekick"
    for _, spec in ipairs(specs) do
      if spec[1] == "folke/snacks.nvim" then kinds = spec.opts.picker.sources.select.kinds end
    end
    system, picker, calls = vim.system, nil, 0
    vim.system = function(cmd, ...)
      if cmd[1] ~= "tmux" then return system(cmd, ...) end
      calls = calls + 1
      assert.are.equal("list-panes", cmd[2])
      return { wait = function() return { code = 0, stdout = "%48 2.1 src\n%59 4.2 src\n%48 0.1 linked\n" } end }
    end
  end)

  after_each(function()
    vim.system = system
    if picker and not picker.closed then picker:close() end
  end)

  local function external(id)
    return { external = true, session = { backend = "tmux", mux_session = "src", tmux_pane_id = id } }
  end

  it("keeps Sidekick layouts out of the standalone Snacks picker", function()
    local previous = PithyVim.pick.picker
    local specs = dofile "lua/pithyvim/plugins/extras/editor/snacks_picker.lua"
    PithyVim.pick.picker = previous
    local sources = specs[1].opts.picker.sources
    assert.is_nil(vim.tbl_get(sources, "select", "kinds", "sidekick_cli"))
    assert.is_nil(vim.tbl_get(sources, "select", "kinds", "sidekick_prompt"))
    assert.are.equal("vscode", kinds.sidekick_cli.layout.preset)
    assert.are.equal("vscode", kinds.sidekick_prompt.layout.preset)
    assert.are.equal(0, calls)
  end)

  it("shows positions once per list and confirms the original session", function()
    local first, second, selected = external "%48", external "%59", nil
    local function label(item)
      local s = item.session
      return ("[%s:%s]"):format(s.mux_backend or s.backend, s.mux_session)
    end
    picker = snacks.picker.select({ first, second, external "%99" }, {
      kind = "sidekick_cli",
      format_item = label,
      snacks = { kinds = kinds, focus = false, format = function(item) return { { label(item) } } end },
    }, function(item) selected = item end)
    assert.is_true(vim.wait(1000, function() return #picker.finder.items == 3 end))
    local items = picker.finder.items
    assert.are.equal(1, calls)
    assert.are.equal("[tmux:src:2.1]", picker.format(items[1], picker)[1][1])
    assert.are.equal("[tmux:src:4.2]", label(items[2]))
    assert.are.equal("[tmux:src]", label(items[3]))
    local function search(pattern, expected)
      picker.input.filter.pattern = pattern
      local done = false
      picker:find({ refresh = false, on_done = function() done = true end })
      assert.is_true(vim.wait(500, function() return done end))
      local results = picker:items()
      assert.are.equal(1, #results, pattern)
      assert.are.equal(expected, results[1].item)
    end
    search("src:2.1", first)
    search("tmux:src:4.2", second)
    search("text:src:4.2", second)
    search("2.1", first)
    search("src:4.2", second)
    assert.are.equal(1, calls)
    picker.opts.actions.confirm(picker, picker:items()[1])
    assert.is_true(vim.wait(500, function() return selected == second end))
    assert.are.equal("[tmux:src]", label(selected))
  end)

  it("skips local tools and keeps original labels on lookup failure", function()
    local transform = kinds.sidekick_cli.transform
    local ctx = { meta = {} }
    transform({}, ctx)
    transform({ session = { backend = "terminal" } }, ctx)
    assert.are.equal(0, calls)
    vim.system = function() return { wait = function() return { code = 1 } end } end
    local item = external "%48"
    local original = item.session
    transform(item, ctx)
    assert.are.equal(original, item.session)
  end)
end)
