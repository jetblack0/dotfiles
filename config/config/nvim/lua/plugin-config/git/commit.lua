local default_map_opts = { noremap = true, silent = false }
local function opt(desc, others)
  return vim.tbl_extend("force", default_map_opts, { desc = desc }, others or {})
end

local git_util = require("utils.git")

local function do_commit(root, msg, tries)
  tries = tries or 0
  local res = vim.system({ "git", "commit", "-m", msg }, { text = true, cwd = root }):wait()
  local out = ((res.stdout or "") .. (res.stderr or "")):gsub("%s+$", "")

  if res.code ~= 0 and out:find("index%.lock.*File exists") and tries < 6 then
    vim.defer_fn(function() do_commit(root, msg, tries + 1) end, 150)
    return
  end

  if res.code == 0 then
    vim.notify(out, vim.log.levels.INFO)
    local ok, gs = pcall(require, "gitsigns")
    if ok then gs.refresh() end
    git_util.refresh_explorer_git(root)
  else
    vim.notify(out, vim.log.levels.ERROR)
  end
end

vim.keymap.set("n", "<leader>gC", function()
  local root = git_util.root()
  if not root then return end
  vim.ui.input({ prompt = "commit -m: " }, function(msg)
    if not msg or msg == "" then return end
    do_commit(root, msg)
  end)
end, opt("Quick git commit -m"))
