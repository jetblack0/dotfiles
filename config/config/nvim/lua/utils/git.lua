local M = {}

--- The repo of the current diff or file, wherever nvim was started. Buffers
--- without a file (explorer, terminal) use nvim's working directory.
--- Says so and returns nil when there is no repo.
--- @return string?
function M.root()
  local ok, codediff = pcall(require, "codediff")
  local diff = ok and codediff.get_session()
  local file = vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) or ""
  local root = diff and diff.git_root
    or vim.fs.root(file ~= "" and file or vim.fn.getcwd(), ".git")
  if not root then
    vim.notify("Not in a git repository", vim.log.levels.WARN)
  end
  return root
end

--- Force the snacks explorer to re-fetch git status and re-render.
--- @param path? string a path inside the repo whose root's cache to invalidate.
---   Defaults to the current buffer's file.
function M.refresh_explorer_git(path)
  path = path or vim.fn.expand("%:p")

  local ok_git, egit = pcall(require, "snacks.explorer.git")
  if ok_git and path and path ~= "" then
    egit.refresh(path) -- sets cache `last = 0` for the matching root
  end

  local ok_watch, watch = pcall(require, "snacks.explorer.watch")
  if ok_watch then
    watch.refresh()
  end
end

return M
