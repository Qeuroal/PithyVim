--{{{> Qeuroal
local function tmux_positions()
  local positions = {}
  local format = "#{pane_id} #{window_index}.#{pane_index} #{session_name}"
  local ok, process = pcall(vim.system, { "tmux", "list-panes", "-a", "-F", format }, { text = true })
  if not ok then return positions end
  local result = process:wait(300)
  if result.code ~= 0 then return positions end
  for line in vim.gsplit(result.stdout or "", "\n", { plain = true }) do
    local id, position, name = line:match "^(%%%d+) (%d+%.%d+) (.+)$"
    if id then positions[id .. " " .. name] = position end
  end
  return positions
end

local function sidekick_position(item, ctx)
  local session = item.session
  if not (item.external and session and session.tmux_pane_id and session.mux_session) then return end
  ctx.meta.positions = ctx.meta.positions or tmux_positions()
  local name = session.mux_session
  local position = ctx.meta.positions[session.tmux_pane_id .. " " .. name]
  if not position then return end

  -- Sidekick formats [backend:session]. Only override the picker copy, never the attached session.
  local target = name .. ":" .. position
  item.session = setmetatable({ mux_session = target }, { __index = session })
  item.text = item.text .. " tmux:" .. target
end
--<}}}

return {
  desc = "Next edit suggestions with the Copilot LSP server",

  -- copilot-language-server
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      local sk = PithyVim.opts("sidekick.nvim") ---@type sidekick.Config|{}
      if vim.tbl_get(sk, "nes", "enabled") ~= false then
        opts.servers = opts.servers or {}
        opts.servers.copilot = opts.servers.copilot or {}
      end
    end,
  },

  -- lualine
  {
    "nvim-lualine/lualine.nvim",
    optional = true,
    event = "VeryLazy",
    opts = function(_, opts)
      local icons = {
        Error = { " ", "DiagnosticError" },
        Inactive = { " ", "MsgArea" },
        Warning = { " ", "DiagnosticWarn" },
        Normal = { PithyVim.config.icons.kinds.Copilot, "Special" },
      }
      table.insert(opts.sections.lualine_x, 2, {
        function()
          local status = require("sidekick.status").get()
          return status and vim.tbl_get(icons, status.kind, 1)
        end,
        cond = function()
          return require("sidekick.status").get() ~= nil
        end,
        color = function()
          local status = require("sidekick.status").get()
          local hl = status and (status.busy and "DiagnosticWarn" or vim.tbl_get(icons, status.kind, 2))
          return { fg = Snacks.util.color(hl) }
        end,
      })

      table.insert(opts.sections.lualine_x, 2, {
        function()
          local status = require("sidekick.status").cli()
          return " " .. (#status > 1 and #status or "")
        end,
        cond = function()
          return #require("sidekick.status").cli() > 0
        end,
        color = function()
          return { fg = Snacks.util.color("Special") }
        end,
      })
    end,
  },

  {
    "folke/sidekick.nvim",
    opts = function(_, opts)
      --{{{> Qeuroal
      opts.nes = vim.tbl_deep_extend("keep", opts.nes or {}, { clear = { esc = false } })

      local status = require("sidekick.status")
      if not status._pithyvim_limit_handler then
        local on_status = status.on_status
        local notified = false

        status.on_status = function(err, res, ctx)
          local message = res and res.message or ""
          if message:lower():find("completions limit reached", 1, true) then
            require("sidekick.nes").disable()
            if not notified then
              notified = true
              PithyVim.warn("Copilot completions limit reached. Sidekick NES has been disabled.")
            end
            return
          end
          return on_status(err, res, ctx)
        end
        status._pithyvim_limit_handler = true
      end
      --<}}}

      -- Accept inline suggestions or next edits
      PithyVim.cmp.actions.ai_nes = function()
        local Nes = require("sidekick.nes")
        if Nes.have() and (Nes.jump() or Nes.apply()) then
          return true
        end
      end
      Snacks.toggle({
        name = "Sidekick NES",
        get = function()
          return require("sidekick.nes").enabled
        end,
        set = function(state)
          require("sidekick.nes").enable(state)
        end,
      }):map("<leader>uN")
    end,
    -- stylua: ignore
    keys = {
      -- nes is also useful in normal mode
      { "<tab>", PithyVim.cmp.map({ "ai_nes" }, "<tab>"), mode = { "n" }, expr = true },
      --{{{> Qeuroal
      { "<leader>C", "<cmd>Sidekick nes clear<cr>", mode = "n", desc = "Clear Sidekick Suggestion" },
      --<}}}
      { "<leader>a", "", desc = "+ai", mode = { "n", "v" } },
      {
        "<c-.>",
        function() require("sidekick.cli").focus() end,
        desc = "Sidekick Focus",
        mode = { "n", "t", "i", "x" },
      },
      {
        "<leader>aa",
        function() require("sidekick.cli").toggle() end,
        desc = "Sidekick Toggle CLI",
      },
      {
        "<leader>as",
        function() require("sidekick.cli").select() end,
        -- Or to select only installed tools:
        -- require("sidekick.cli").select({ filter = { installed = true } })
        desc = "Select CLI",
      },
      {
        "<leader>ad",
        function() require("sidekick.cli").close() end,
        desc = "Detach a CLI Session",
      },
      {
        "<leader>at",
        function() require("sidekick.cli").send({ msg = "{this}" }) end,
        mode = { "x", "n" },
        desc = "Send This",
      },
      {
        "<leader>af",
        function() require("sidekick.cli").send({ msg = "{file}" }) end,
        desc = "Send File",
      },
      {
        "<leader>av",
        function() require("sidekick.cli").send({ msg = "{selection}" }) end,
        mode = { "x" },
        desc = "Send Visual Selection",
      },
      {
        "<leader>ap",
        function() require("sidekick.cli").prompt() end,
        mode = { "n", "x" },
        desc = "Sidekick Select Prompt",
      },
    },
  },

  {
    "folke/snacks.nvim",
    optional = true,
    opts = {
      picker = {
        --{{{> Qeuroal
        sources = {
          select = {
            kinds = {
              sidekick_cli = {
                layout = { preset = "vscode" },
                transform = sidekick_position,
                filter = {
                  transform = function(_, filter)
                    -- Snacks otherwise treats the tmux session name as a search field.
                    local pattern = filter.pattern
                    if pattern:match "^[%w_%-]+:%d+%.%d+$" or pattern:match "^tmux:[%w_%-]+:%d+%.%d+$" then
                      filter.pattern = "text:'" .. pattern .. "'"
                    end
                  end,
                },
              },
              sidekick_prompt = {
                layout = { preset = "vscode" },
              },
            },
          },
        },
        --<}}}
        actions = {
          sidekick_send = function(...)
            return require("sidekick.cli.picker.snacks").send(...)
          end,
        },
        win = {
          input = {
            keys = {
              ["<a-a>"] = {
                "sidekick_send",
                mode = { "n", "i" },
              },
            },
          },
        },
      },
    },
  },
}
