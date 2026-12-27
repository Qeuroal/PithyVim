---@module "luassert"

require("pithyvim.config")

describe("Lua language server", function()
  local original

  before_each(function()
    original = vim.g.pithyvim_lua_lsp
  end)

  after_each(function()
    vim.g.pithyvim_lua_lsp = original
  end)

  local function check(choice, expected)
    vim.g.pithyvim_lua_lsp = choice
    -- The server choice is read when the spec is loaded.
    for _, spec in ipairs(dofile("lua/pithyvim/plugins/lsp/init.lua")) do
      if spec[1] == "neovim/nvim-lspconfig" then
        local servers = spec.opts().servers
        assert.are.equal(expected == "lua_ls", servers.lua_ls.enabled)
        assert.are.equal(expected == "emmylua_ls", servers.emmylua_ls.enabled)
        return
      end
    end
    error("nvim-lspconfig spec not found")
  end

  it("enables only LuaLS by default or when explicitly selected", function()
    check(nil, "lua_ls")
    check("lua_ls", "lua_ls")
  end)

  it("enables only EmmyLua when selected", function()
    check("emmylua_ls", "emmylua_ls")
  end)
end)
