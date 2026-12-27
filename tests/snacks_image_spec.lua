---@module "luassert"

describe("Snacks image files", function()
  local function check(scenario)
    local root = vim.fn.tempname()
    vim.fn.mkdir(root, "p")
    local snacks = require("lazy.core.config").plugins["snacks.nvim"].dir
    local result = vim
      .system({
        vim.v.progpath,
        "--headless",
        "-u",
        "NONE",
        "-i",
        "NONE",
        "-n",
        "-l",
        "tests/fixtures/snacks_image.lua",
        snacks,
        root,
        scenario,
      }, {
        text = true,
        env = {
          XDG_CONFIG_HOME = root .. "/config",
          XDG_DATA_HOME = root .. "/data",
          XDG_STATE_HOME = root .. "/state",
          XDG_CACHE_HOME = root .. "/cache",
          NVIM_LOG_FILE = root .. "/nvim.log",
        },
      })
      :wait(15000)
    vim.fn.delete(root, "rf")
    assert.are.equal(0, result.code, result.stdout .. result.stderr)
  end

  it("writes existing edits while rendering is active and after it stops", function() check "edits" end)

  it("keeps standalone and Picker previews working across repeated toggles", function() check "toggles" end)

  it("displays the next image when :edit reuses the empty buffer from :enew", function() check "reuse" end)

  it("applies image options before loading the module at startup", function() check "startup" end)

  it("can disable startup math before the first file read", function() check "math" end)

  it("ignores late terminal detection after reloading an ordinary file", function() check "pending" end)

  it("finishes a pending file preview if rendering is turned off", function() check "pending_off" end)
end)
