local helpers = require("utils.helpers")
local nvim_lint = helpers.safe_require("lint")

if not nvim_lint then return end

-- Jenkins pipelines, checked offline. `diagnostics` are what Jenkins would
-- reject, `findings` are security advice.
local severity = vim.diagnostic.severity
local finding_severity = { high = severity.WARN, medium = severity.HINT, low = severity.HINT }

nvim_lint.linters.jenkins_lint = {
  cmd = "jenkins-lint",
  args = { "--output-format", "json" },
  ignore_exitcode = true,
  parser = function(output)
    local ok, files = pcall(vim.json.decode, output)
    local out = {}
    for _, file in ipairs(ok and files or {}) do
      local function add(item, level)
        out[#out + 1] = {
          lnum = item.line - 1,
          col = item.column - 1,
          end_lnum = item.end_line and item.end_line - 1,
          end_col = item.end_column and item.end_column - 1,
          severity = level,
          source = "jenkins-lint",
          code = item.rule or item.code,
          message = item.message,
        }
      end
      for _, item in ipairs(file.diagnostics) do
        add(item, item.severity == "error" and severity.ERROR or severity.WARN)
      end
      for _, item in ipairs(file.findings) do
        add(item, finding_severity[item.severity])
      end
    end
    return out
  end,
}

nvim_lint.linters_by_ft = {
  nix = { "statix" },
  groovy = vim.fn.executable("jenkins-lint") == 1 and { "jenkins_lint" } or nil,
  -- lua = { "luacheck" },
  -- sh = { "shellcheck" },
  -- yaml = { "yamllint" },
}

local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
  group = lint_augroup,
  callback = function()
    nvim_lint.try_lint()
  end,
})
