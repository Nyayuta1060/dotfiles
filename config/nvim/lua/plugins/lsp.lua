return {
  {
    "hrsh7th/cmp-nvim-lsp",
    config = function()
      local tools = require("nyayuta.tools")
      local capabilities = require("cmp_nvim_lsp").default_capabilities(
        vim.lsp.protocol.make_client_capabilities()
      )

      local function typst_root(path)
        local markers = vim.fs.find({ "typst.toml", ".git" }, { path = path, upward = true })
        if #markers > 0 then
          return vim.fs.dirname(markers[1])
        end
        return vim.fs.dirname(path)
      end

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "typst",
        callback = function(event)
          local tinymist = tools.executable("tinymist", "~/.local/bin/tinymist")
          if not tinymist then
            return
          end

          local name = vim.api.nvim_buf_get_name(event.buf)
          if name == "" then
            return
          end

          for _, client in ipairs(vim.lsp.get_active_clients({ bufnr = event.buf })) do
            if client.name == "tinymist" then
              return
            end
          end

          vim.lsp.start({
            name = "tinymist",
            cmd = { tinymist },
            root_dir = typst_root(name),
            capabilities = capabilities,
          }, { bufnr = event.buf })
        end,
      })
    end,
  },
}
