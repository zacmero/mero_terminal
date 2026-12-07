return {
  {
    "NvChad/nvim-colorizer.lua",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("colorizer").setup({
        filetypes = {
          "*",
          css = { rgb_fn = true, hsl_fn = true },
          html = { names = true },
          javascript = { names = true },
          javascriptreact = { names = true },
          scss = { names = true },
          typescript = { names = true },
          typescriptreact = { names = true },
          vue = { names = true },
          svelte = { names = true },
          astro = { names = true },
        },
        user_default_options = {
          tailwind = true,
          mode = "background",
          always_update = true,
          names = false,
        },
      })
    end,
  },
  {
    "uga-rosa/ccc.nvim",
    cmd = { "CccPick", "CccHighlighterToggle", "CccConvert" },
    keys = {
      { "<leader>cp", "<cmd>CccPick<cr>", desc = "Pick Color" },
      { "<leader>ch", "<cmd>CccHighlighterToggle<cr>", desc = "Toggle Color Highlighting" },
      { "<leader>cC", "<cmd>CccConvert<cr>", desc = "Convert Color" },
    },
    opts = {
      highlighter = {
        auto_enable = true,
        lsp = true,
      },
    },
  },
  {
    "windwp/nvim-ts-autotag",
    ft = {
      "html",
      "javascriptreact",
      "typescriptreact",
      "svelte",
      "vue",
      "astro",
      "xml",
    },
    opts = {},
  },
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      local commands = {
        cssls = "vscode-css-language-server",
        emmet_language_server = "emmet-language-server",
        html = "vscode-html-language-server",
        tailwindcss = "tailwindcss-language-server",
        ts_ls = "typescript-language-server",
      }
      local has_node = vim.fn.executable("node") == 1
      local can_install = has_node and vim.fn.executable("npm") == 1
      for server, command in pairs(commands) do
        if opts.servers[server] == nil then
          -- Leave Mason idle on hosts without Node/npm, including lite installs.
          opts.servers[server] = {
            mason = can_install,
            enabled = has_node and (can_install or vim.fn.executable(command) == 1),
          }
        end
      end
    end,
  },
}
