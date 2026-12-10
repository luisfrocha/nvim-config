return {
  "mason-org/mason.nvim",
  dependencies = {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
  },
  config = function()
    local mason = require("mason")
    mason.setup({
      ui = {
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    })

    local mason_tool_installer = require("mason-tool-installer")
    mason_tool_installer.setup({
      ensure_installed = {
        -- 🗂️ LANGUAGE SERVERS
        "json-lsp", -- JSON support
        vim.fn.executable("go") == 1 and "sqls" or nil, -- SQL language server (Mason builds it with Go)
        "vue-language-server", -- Vue/Nuxt support (Volar)
        "vtsls", -- TypeScript/React support
        "tailwindcss-language-server", -- Tailwind CSS
        "css-lsp", -- CSS/SCSS support
        "html-lsp", -- HTML support
        "emmet-ls", -- HTML/CSS expansions
        -- NOTE: oxc-language-server is not in Mason's registry yet — skip for now
        "lua-language-server", -- Lua (essential for Neovim config!)

        -- ⚡ FORMATTERS & LINTERS
        "oxlint", -- Fast JS/TS linter (used when .oxlintrc.json is present)
        "eslint_d", -- ESLint daemon (used when eslint config is present)
        "oxfmt", -- Fast formatter, reads .prettierrc (replaces prettierd)
        "stylua", -- Lua formatter (for Neovim config)

        -- 📝 NOTES:
        -- • Elixir uses elixir-tools (NextLS), not Mason
        -- • Removed unnecessary tools: cssmodules, htmlbeautifier, rustywind, yaml
        -- • Kept lua-language-server for Neovim config development
      },
    })
  end,
}
