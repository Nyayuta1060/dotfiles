return {
  {
    "chomosuke/typst-preview.nvim",
    ft = "typst",
    cmd = {
      "TypstPreview",
      "TypstPreviewStop",
      "TypstPreviewToggle",
      "TypstPreviewUpdate",
      "TypstPreviewFollowCursor",
      "TypstPreviewNoFollowCursor",
      "TypstPreviewFollowCursorToggle",
      "TypstPreviewSyncCursor",
    },
    version = "1.*",
    opts = function()
      local tinymist = require("nyayuta.tools").executable("tinymist", "~/.local/bin/tinymist")
      return {
        dependencies_bin = {
          tinymist = tinymist,
        },
      }
    end,
    keys = {
      { "<leader>tp", "<cmd>TypstPreviewToggle<cr>", desc = "Toggle Typst preview" },
      { "<leader>tf", "<cmd>TypstPreviewFollowCursorToggle<cr>", desc = "Toggle Typst preview follow cursor" },
    },
  },
}
