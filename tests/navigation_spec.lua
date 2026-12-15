---@module "luassert"

describe("pane navigation", function()
  local function with_setup(run)
    local ctx = { env = {}, systems = {}, tmux_calls = {}, notifications = {}, executables = {} }
    local mappings = {}
    local status = { shell_error = 0 }
    local test_vim = setmetatable({
      env = ctx.env,
      v = status,
      fn = {
        executable = function(binary)
          return ctx.executables[binary] and 1 or 0
        end,
        system = function(command)
          ctx.systems[#ctx.systems + 1] = command
          status.shell_error = ctx.exit_code or 0
          return ctx.output or ""
        end,
      },
      keymap = {
        set = function(_, lhs, callback)
          mappings[lhs] = callback
        end,
      },
      notify = function(message, level)
        ctx.notifications[#ctx.notifications + 1] = { message, level }
      end,
    }, { __index = vim })
    local tmux = { setup = function() end }
    for _, direction in ipairs({ "Left", "Down", "Up", "Right", "LastActive", "Next" }) do
      local name = "NvimTmuxNavigate" .. direction
      tmux[name] = function()
        ctx.tmux_calls[#ctx.tmux_calls + 1] = name
      end
    end
    ctx.find_callback = function(lhs)
      return assert(mappings[lhs], "missing mapping: " .. lhs)
    end

    local load = assert(loadfile("lua/pithyvim/plugins/config/pane_navigation.lua"))
    setfenv(load, {
      vim = test_vim,
      ipairs = ipairs,
      pcall = pcall,
      require = function(name)
        assert.are.equal("nvim-tmux-navigation", name)
        return tmux
      end,
    })

    vim.cmd("tabnew")
    local ok, err = xpcall(function()
      load().setup()
      run(ctx)
    end, debug.traceback)
    vim.cmd("tabclose!")
    if not ok then
      error(err)
    end
  end

  it("delegates Neovim split navigation without a multiplexer", function()
    with_setup(function(ctx)
      vim.cmd("vsplit")
      vim.cmd("wincmd l")
      local right = vim.api.nvim_get_current_win()

      ctx.find_callback("<C-h>")()

      assert.are.equal(right, vim.api.nvim_get_current_win())
      assert.same({}, ctx.systems)
      assert.same({ "NvimTmuxNavigateLeft" }, ctx.tmux_calls)
    end)
  end)

  it("moves between Neovim splits before crossing to herdr", function()
    with_setup(function(ctx)
      ctx.env.HERDR_PANE_ID = "w-test:p1"
      ctx.env.HERDR_BIN_PATH = "/fake/herdr"
      vim.cmd("vsplit")
      vim.cmd("wincmd l")
      local right = vim.api.nvim_get_current_win()

      ctx.find_callback("<C-h>")()

      assert.are_not.equal(right, vim.api.nvim_get_current_win())
      assert.same({}, ctx.systems)
    end)
  end)

  it("focuses the neighbouring herdr pane at a split edge", function()
    with_setup(function(ctx)
      ctx.env.HERDR_PANE_ID = "w-test:p1"
      ctx.env.HERDR_BIN_PATH = "/opt/herdr"
      ctx.executables["/opt/herdr"] = true

      ctx.find_callback("<C-l>")()

      assert.same({
        { "/opt/herdr", "pane", "focus", "--direction", "right", "--pane", "w-test:p1" },
      }, ctx.systems)
    end)
  end)

  it("falls back to the herdr binary on PATH when HERDR_BIN_PATH is unset", function()
    with_setup(function(ctx)
      ctx.env.HERDR_PANE_ID = "w-test:p1"

      ctx.find_callback("<C-j>")()

      assert.same({
        { "herdr", "pane", "focus", "--direction", "down", "--pane", "w-test:p1" },
      }, ctx.systems)
    end)
  end)

  it("uses herdr-app inside the Herdr desktop app", function()
    with_setup(function(ctx)
      ctx.env.HC_TERMINAL_ID = "t1"
      ctx.env.TMUX = "/tmp/tmux-1000/default,1,0"

      ctx.find_callback("<C-k>")()

      assert.same({
        { "herdr-app", "do", "pane.go", "--direction", "up" },
      }, ctx.systems)
      assert.same({}, ctx.tmux_calls)
    end)
  end)

  it("uses PATH when the inherited Herdr binary disappears", function()
    with_setup(function(ctx)
      ctx.env.HERDR_PANE_ID = "w-test:p1"
      ctx.env.HERDR_BIN_PATH = "/missing/herdr"

      ctx.find_callback("<C-l>")()

      assert.same({
        { "herdr", "pane", "focus", "--direction", "right", "--pane", "w-test:p1" },
      }, ctx.systems)
    end)
  end)

  it("reports a failing Herdr command", function()
    with_setup(function(ctx)
      ctx.env.HERDR_PANE_ID = "w-test:p1"
      ctx.exit_code = 1
      ctx.output = "pane unavailable\n"

      ctx.find_callback("<C-l>")()

      assert.same({ { "herdr pane navigation failed: pane unavailable", vim.log.levels.ERROR } }, ctx.notifications)
    end)
  end)

  it("keeps tmux navigation outside herdr", function()
    with_setup(function(ctx)
      ctx.env.TMUX = "/tmp/tmux-1000/default,1,0"
      vim.cmd("vsplit")
      vim.cmd("wincmd l")
      local right = vim.api.nvim_get_current_win()

      ctx.find_callback("<C-h>")()

      assert.same({ "NvimTmuxNavigateLeft" }, ctx.tmux_calls)
      assert.are.equal(right, vim.api.nvim_get_current_win())
      assert.same({}, ctx.systems)
    end)
  end)

  it("delegates navigation at a split edge outside a multiplexer", function()
    with_setup(function(ctx)
      ctx.find_callback("<C-h>")()

      assert.same({ "NvimTmuxNavigateLeft" }, ctx.tmux_calls)
      assert.same({}, ctx.systems)
    end)
  end)

  it("keeps last-active and next-pane mappings", function()
    with_setup(function(ctx)
      ctx.find_callback("<C-\\>")()
      ctx.find_callback("<C-Space>")()

      assert.same({ "NvimTmuxNavigateLastActive", "NvimTmuxNavigateNext" }, ctx.tmux_calls)
    end)
  end)
end)
