-- Preview markdown inside nvim: render-markdown plus inline images, one toggle.
local M = {}

local inline = {} -- buffer -> its snacks inline images

local function show_images(buf)
  if not Snacks.image.terminal.env().placeholders then return end
  if inline[buf] then
    inline[buf].update = nil
    inline[buf]:update()
  else
    inline[buf] = Snacks.image.inline.new(buf)
  end
end

-- Snacks has no way to turn inline images off, so stop its updates by hand.
local function hide_images(buf)
  local images = inline[buf]
  if not images then return end
  images.update = function() end
  Snacks.image.placement.clean(buf)
  images.imgs, images.idx = {}, {}
end

function M.toggle()
  local buf = vim.api.nvim_get_current_buf()
  local render = require("render-markdown")
  local on = not render.get(buf)
  render.set_buf(on)
  if on then show_images(buf) else hide_images(buf) end
end

return M
