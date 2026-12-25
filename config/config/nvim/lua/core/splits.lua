-- ctrl+h/j/k/l moves between splits. At the edge it carries on into the next
-- herdr pane, or wraps around inside nvim when there is none.
-- The other half is herdr/navigate.sh, which passes the keys to nvim.
local DIRECTION = { h = "left", j = "down", k = "up", l = "right" }
local REVERSE = { h = "l", j = "k", k = "j", l = "h" }

local function is_float(win)
  return vim.api.nvim_win_get_config(win).relative ~= ""
end

local function wrap_around(key)
  vim.cmd("99wincmd " .. REVERSE[key])
end

local function area(win)
  local pos = vim.fn.win_screenpos(win)
  return {
    top = pos[1], bottom = pos[1] + vim.api.nvim_win_get_height(win),
    left = pos[2], right = pos[2] + vim.api.nvim_win_get_width(win),
  }
end

-- wincmd can't tell what is next to a float, so compare screen positions.
local function split_beside_float(key)
  local me = area(0)
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if not is_float(win) then
      local it = area(win)
      local same_columns = it.left < me.right and it.right > me.left
      local same_rows = it.top < me.bottom and it.bottom > me.top
      if (key == "h" and same_rows and it.right <= me.left)
        or (key == "l" and same_rows and it.left >= me.right)
        or (key == "k" and same_columns and it.bottom <= me.top)
        or (key == "j" and same_columns and it.top >= me.bottom) then
        return win
      end
    end
  end
end

-- True when herdr had a pane that way and moved to it.
local function herdr_focus(key)
  if not vim.env.HERDR_ENV then return false end
  local ok, focus = pcall(function()
    local cmd = { vim.env.HERDR_BIN_PATH or "herdr", "pane", "focus", "--direction", DIRECTION[key], "--current" }
    local res = vim.system(cmd, { text = true }):wait(1000)
    return vim.json.decode(res.stdout).result.focus
  end)
  return ok and focus.changed == true
end

local function move(key)
  if is_float(0) then
    local win = split_beside_float(key)
    if win then
      vim.api.nvim_set_current_win(win)
    else
      herdr_focus(key)
    end
  elseif vim.fn.winnr() ~= vim.fn.winnr(key) then
    vim.cmd.wincmd(key)
  elseif not herdr_focus(key) then
    wrap_around(key)
  end
end

-- Swap buffers with the next split and stay in this one.
local function swap(key)
  if is_float(0) then return end
  local win, buf, view = vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf(), vim.fn.winsaveview()
  if vim.fn.winnr() ~= vim.fn.winnr(key) then
    vim.cmd.wincmd(key)
  else
    wrap_around(key)
  end
  local other_buf, other_view = vim.api.nvim_get_current_buf(), vim.fn.winsaveview()

  vim.api.nvim_win_set_buf(0, buf)
  vim.fn.winrestview(view)
  vim.api.nvim_set_current_win(win)
  vim.api.nvim_win_set_buf(0, other_buf)
  vim.fn.winrestview(other_view)
end


-- Keymaps
-- ---------------------------------------------
for key, direction in pairs(DIRECTION) do
  vim.keymap.set({ "n", "t" }, "<C-" .. key .. ">", function() move(key) end,
    { desc = "Go to the split or pane: " .. direction })
end
for arrow, key in pairs({ Left = "h", Down = "j", Up = "k", Right = "l" }) do
  vim.keymap.set("n", "<leader><a-" .. arrow .. ">", function() swap(key) end,
    { desc = "Swap buffers with the split: " .. DIRECTION[key] })
end
