---@module "luassert"

local Config = require("lazy.core.config")
local Plugin = require("lazy.core.plugin")
local PithyConfig = require("pithyvim.config")

local markdown = "pithyvim.plugins.extras.lang.markdown"
local oxc = "pithyvim.plugins.extras.lang.typescript.oxc"
local prettier = "pithyvim.plugins.extras.formatting.prettier"

describe("Markdown formatting", function()
  local original_spec, original_imports, original_extras, on_very_lazy

  before_each(function()
    -- Only the imports in each case should affect has_extra().
    original_spec, original_imports = Config.spec, Config.options.spec
    original_extras, on_very_lazy = PithyConfig.json.data.extras, PithyVim.on_very_lazy
    Config.options.spec, PithyConfig.json.data.extras = {}, {}
    PithyVim.on_very_lazy = function() end
  end)

  after_each(function()
    Config.spec, Config.options.spec = original_spec, original_imports
    PithyConfig.json.data.extras, PithyVim.on_very_lazy = original_extras, on_very_lazy
  end)

  local function check(extras, expected)
    local specs = { { "stevearc/conform.nvim" } }
    for _, extra in ipairs(extras) do
      specs[#specs + 1] = { import = extra }
    end
    Config.spec = Plugin.Spec.new(specs, { pkg = false })
    assert.same({}, Config.spec.notifs)
    local opts = Plugin.values(Config.spec.plugins["conform.nvim"], "opts", false)
    assert.same(expected, opts.formatters_by_ft.markdown)
    assert.same(expected, opts.formatters_by_ft["markdown.mdx"])
  end

  it("uses Prettier when Oxc is not enabled", function()
    local expected = { "prettier", "markdownlint-cli2", "markdown-toc" }
    check({ markdown }, expected)
    check({ markdown, prettier }, expected)
  end)

  it("uses Oxfmt when Oxc is enabled", function()
    check({ markdown, oxc }, { "oxfmt", "markdownlint-cli2", "markdown-toc" })
  end)

  it("does not run Prettier after Oxfmt regardless of import order", function()
    local expected = { "oxfmt", "markdownlint-cli2", "markdown-toc" }
    check({ prettier, markdown, oxc }, expected)
    check({ oxc, markdown, prettier }, expected)
  end)

  it("lets the Prettier extra handle Markdown on its own", function()
    check({ prettier }, { "prettier" })
  end)
end)
