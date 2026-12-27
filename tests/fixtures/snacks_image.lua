local snacks, root, scenario = unpack(arg)
vim.env.TMUX = nil
vim.opt.rtp:prepend(snacks)
vim.g.mapleader = " "
require "snacks"
local spec = dofile("lua/pithyvim/plugins/util.lua")[1]
spec.init()
local opts = vim.deepcopy(spec.opts)
if scenario == "startup" or scenario == "reuse" then
  opts.image = {
    enabled = true,
    force = true,
    formats = { "png" },
    math = { enabled = false },
    doc = { enabled = false, max_width = 17 },
  }
elseif scenario == "math" then
  opts.image.math.enabled = true
end
spec.config(nil, opts)

local images = vim.fn.maparg(" ti", "n", false, true).callback
local math = vim.fn.maparg(" tm", "n", false, true).callback
local png, pdf = root .. "/sample.png", root .. "/sample.pdf"
vim.fn.writefile({ "original" }, png)
vim.fn.writefile({ "original" }, pdf)

local function write(file, content)
  vim.fn.setline(1, content)
  vim.cmd.write()
  assert(not vim.bo.modified)
  assert(vim.fn.readfile(file)[1] == content, "write did not reach disk: " .. file)
end

local function flush_scheduled()
  local done = false
  vim.schedule(function() done = true end)
  assert(vim.wait(1000, function() return done end), "preview callback queue did not drain")
end

if scenario == "edits" then
  assert(not package.loaded["snacks.image"], "loaded image module before first toggle")
  vim.cmd.edit(pdf)
  assert(vim.fn.getline(1) == "original")
  vim.fn.setline(1, "edited")
  math()
  math()
  vim.cmd.write()
  vim.cmd.bdelete()
  assert(vim.fn.readfile(pdf)[1] == "edited", "lost edits made before toggling math")
  vim.cmd.edit(png)
  images()
  write(png, "still editable")
  images()
  write(png, "saved")
  return
end

if scenario == "math" then
  math()
  vim.cmd.edit(pdf)
  assert(vim.fn.getline(1) == "original")
  write(pdf, "edited")
  return
end

if scenario == "reuse" then
  -- Use a real 1x1 PNG and the real placement lifecycle without requiring ImageMagick or a terminal.
  local data =
    vim.base64.decode "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="
  Snacks.image.image.convert = function(self) return self.src end
  local terminal = Snacks.image.terminal
  terminal.env = function() return { supported = true, placeholders = true } end
  local placed = 0
  terminal.write = function(packet)
    if packet:find("[>q", 1, true) then
      local response = { sequence = "\027P>|kitty 0.41.0\027\\" }
      vim.schedule(function() vim.api.nvim_exec_autocmds("TermResponse", { data = response }) end)
    elseif packet:find("a=p", 1, true) then
      placed = placed + 1
    end
  end

  local function preview(file)
    local previous = placed
    local fd = assert(io.open(file, "wb"))
    fd:write(data)
    fd:close()
    vim.cmd.edit(file)
    assert(vim.wait(1000, function() return placed > previous end), "missing image placement for " .. file)
    local marks = vim.api.nvim_buf_get_extmarks(0, Snacks.image.placement.ns, 0, -1, {})
    assert(#marks > 0, "missing image extmarks for " .. file)
  end

  preview(png)
  vim.cmd.enew()
  local empty = vim.api.nvim_get_current_buf()
  preview(root .. "/second.png")
  assert(vim.api.nvim_get_current_buf() == empty, "expected :edit to reuse the unnamed buffer")
  return
end

if scenario == "pending" or scenario == "pending_off" then
  images()
  local ready
  Snacks.image.terminal.detect = function(callback) ready = callback end
  vim.cmd.edit(png)
  assert(ready, "expected terminal detection")
  images()
  Snacks.image.terminal.detect = function(callback) callback {} end
  Snacks.image.supports_terminal = function() return false end
  if scenario == "pending_off" then
    ready {}
    flush_scheduled()
    assert(not Snacks.image.config.enabled)
    assert(not vim.bo.modifiable and vim.fn.getline(1) ~= "", "empty preview after terminal detection")
    return
  end
  vim.cmd "edit!"
  vim.fn.setline(1, "edited")
  images()
  ready {}
  flush_scheduled()
  assert(vim.bo.modified and vim.bo.modifiable and vim.fn.getline(1) == "edited")
  vim.cmd.write()
  assert(vim.fn.readfile(png)[1] == "edited")
  return
end

if scenario == "startup" then
  local config = Snacks.image.config
  assert(config.force and not config.doc.enabled and config.doc.max_width == 17, "ignored image overrides")
  assert(vim.deep_equal(config.formats, { "png" }))
  assert(vim.deep_equal(opts.image.formats, { "png" }))
  assert(not Snacks.image.supports_file(pdf))
else
  assert(not package.loaded["snacks.image"])
  images()
end

-- Exercise real Snacks file and Picker dispatch without a graphical terminal.
local previews = {}
Snacks.image.terminal.detect = function(callback) callback {} end
Snacks.image.supports_terminal = function() return true end
Snacks.image.placement.new = function(buf, src) previews[#previews + 1] = { buf, src } end

local function check_previews()
  vim.cmd.edit(png)
  flush_scheduled()
  assert(vim.deep_equal(previews, { { vim.api.nvim_get_current_buf(), png } }), "expected one standalone preview")
  assert(not pcall(vim.cmd, "write!"), "preview did not reject a forced write")
  assert(vim.fn.readfile(png)[1] == "original")

  local scratch = vim.api.nvim_create_buf(false, true)
  require("snacks.picker.preview").file {
    item = { file = png },
    preview = { scratch = function() return scratch end, set_title = function() end },
  }
  assert(#previews == 2 and vim.deep_equal(previews[2], { scratch, png }), "Picker preview was lost")
  vim.api.nvim_buf_delete(scratch, { force = true })
  previews = {}
end

check_previews()
images()
vim.cmd "edit!"
assert(vim.fn.getline(1) == "original" and vim.bo.modifiable and vim.bo.buftype == "" and vim.bo.filetype ~= "image")
write(png, "original")
vim.cmd.bdelete()
images()
check_previews()
images()
vim.cmd.bdelete()
vim.cmd.edit(pdf)
assert(vim.fn.getline(1) == "original")
write(pdf, "edited")
