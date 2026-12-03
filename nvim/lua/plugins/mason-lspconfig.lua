return {
  "mason-org/mason-lspconfig.nvim",
  dependencies = {
    "mason.nvim",
  },
  opts = {
    ensure_installed = {
      "cssls",
      "cssmodules_ls",
      "elixirls", -- Used by LazyVim's Elixir extra
      "emmet_ls",
      -- no "eslint" here: JS/Vue linting runs through nvim-lint (eslint_d/oxlint,
      -- see plugins/nvim-lint.lua). Running the eslint LSP server too would
      -- double every diagnostic and re-trigger the placeholder.js/-32603 crashes.
      "html",
      "jsonls",
      "lua_ls",
      "tailwindcss",
      "yamlls",
    },
  },
}
