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
        -- 1 column for the scroll symbols + 4 for the "4x2" dot encoding, so
        -- the full line-length picture fits in 5 columns (was 10). Keep
        -- show_integration_count off or the count column truncates the dots.
        width = 10,
        -- GUI-only pseudo-transparency (Neovide); terminal UIs ignore it.
        winblend = 20,
        -- No integration-count column inside a 5-column strip.
        show_integration_count = false,
      },
    })
    map.open()
  end,
}
