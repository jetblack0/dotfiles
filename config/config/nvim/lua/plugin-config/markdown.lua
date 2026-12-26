-- Markdown previews: inside nvim (render-markdown plus inline images) and in
-- the browser (live-preview).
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

local in_browser -- the file live-preview is showing

function M.toggle_browser()
  local preview = require("livepreview")
  local file = vim.api.nvim_buf_get_name(0)
  if preview.is_running() and in_browser == file then
    return preview.close()
  end
  in_browser = file
  -- It serves the cwd. For a file outside of it, serve the file's own folder.
  local outside = vim.fs.relpath(vim.uv.cwd(), file) == nil
  require("livepreview.config").set({ dynamic_root = outside })
  vim.cmd("LivePreview start")
end

return M
