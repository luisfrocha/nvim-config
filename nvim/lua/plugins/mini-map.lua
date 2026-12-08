return {
  "nvim-mini/mini.map",
  version = false,
  event = "BufReadPost",
  keys = {
    {
      "<leader>mm",
      function()
        require("mini.map").toggle()
      end,
      desc = "Toggle Minimap",
    },
  },
  config = function()
    local map = require("mini.map")
    map.setup({
      integrations = {
        map.gen_integration.builtin_search(),
        map.gen_integration.diagnostic(),
        map.gen_integration.diff(),
      },
      symbols = {
        encode = map.gen_encode_symbols.dot("4x2"),
        scroll_line = "▶",
        scroll_view = "┃",
      },
      window = {
        focusable = true,
        side = "right",
        -- Width includes the 1-column scrollbar and, when shown, the 1-column
        -- integration count, so 10 (the default) leaves 9 columns for the
        -- "4x2" dot encoding.
        width = 10,
        -- GUI-only pseudo-transparency (Neovide); terminal UIs ignore it.
        winblend = 20,
        -- Off, so the count column doesn't take one of the encoding columns.
        show_integration_count = false,
      },
    })
    map.open()
  end,
}
