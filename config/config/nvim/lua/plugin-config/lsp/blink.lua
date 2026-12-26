local helpers = require("utils.helpers")
local blink = helpers.safe_require("blink.cmp")

if not blink then return end

blink.setup {
  keymap = {
    preset = "default",
    -- In a snippet, Tab moves to the next field unless you picked an entry.
    ["<Tab>"] = {
      function(cmp)
        if cmp.snippet_active() then return cmp.accept() end
        return cmp.select_and_accept()
      end,
      "snippet_forward",
      "fallback",
    },
    ['<S-Tab>'] = { 'snippet_backward', "fallback" },
    ["<a-k>"] = { "select_prev", "fallback" },
    ["<a-j>"] = { "select_next", "fallback" },
    ["<C-u>"] = { "scroll_documentation_up", "fallback" },
    ["<C-d>"] = { "scroll_documentation_down", "fallback" },
    ["<a-e>"] = { "cancel", "fallback" },
    ["<a-m>"] = { "show", "fallback" },
    -- ["<a-space>"] = {
    --   function(cmp)
    --     cmp.show({ providers = { 'snippets' } })
    --   end
    -- },
    ['<C-space>'] = { 'show', 'show_documentation', 'hide_documentation' },
    -- ["<Tab>"] = { "snippet_forward" },
  },

  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
    providers = {
      -- Kubernetes snippets in helm templates too.
      snippets = { opts = { extended_filetypes = { helm = { "yaml" } } } },
    },
  },

  appearance = {
    nerd_font_variant = "mono",
  },

  completion = {
    list = {
      selection = {
        preselect = function() return not blink.snippet_active({ direction = 1 }) end,
      },
    },
    documentation = {
      auto_show = true,
    },
    menu = {
      draw = {
        columns = {
          { 'kind_icon', 'label', gap = 2 },
          { 'label_description', gap = 1 },
          { 'source_name' },
        },
      },
    }
  },

  cmdline = {
    completion = {
      ghost_text = {
        enabled = true
      },
      menu = {
        auto_show = false,
      },
    },
    keymap = {
      -- ['<Tab>'] = { 'show', "select_and_accept" },
      ['<Tab>'] = { 'show_and_insert_or_accept_single', 'select_next' },
      ['<S-Tab>'] = { 'show_and_insert_or_accept_single', 'select_prev' },
      ["<a-k>"] = { "select_prev", "fallback" },
      ["<a-j>"] = { "select_next", "fallback" },
      ["<a-e>"] = { "cancel", "fallback" },
      ["<a-m>"] = { "show", "fallback" },
    },
  },

  fuzzy = {
    implementation = "prefer_rust_with_warning"
  },
}


-- Additional keybindings
-- ---------------------------------------------
-- vim.keymap.set("n", "<leader>z", function()
--   blink.setup.buffer({ enabled = false }) 
--     vim.notify("Turn off cmp", vim.log.levels.INFO, { title = "Autocomplete" })
-- end, { desc = "Turn off blink.cmp" })
--
-- vim.keymap.set("n", "<leader>x", function()
--     vim.notify("Turn on blink.cmp", vim.log.levels.INFO, { title = "Autocomplete" })
--   blink.setup.buffer({ enabled = true }) 
-- end, { desc = "Turn on cmp" })
