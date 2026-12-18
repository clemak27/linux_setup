return {
  set_mappings = function()
    local telescope = require("telescope.builtin")
    local bufopts = { noremap = true, silent = true, buffer = bufnr }

    vim.keymap.set("n", "ga", vim.lsp.buf.code_action, bufopts)
    vim.keymap.set("n", "gd", telescope.lsp_definitions, bufopts)
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, bufopts)
    vim.keymap.set("n", "gi", telescope.lsp_implementations, bufopts)
    vim.keymap.set("n", "gr", function()
      telescope.lsp_references({ show_line = false })
    end, bufopts)
    vim.keymap.set("n", "gR", vim.lsp.buf.rename, bufopts)
    vim.keymap.set("n", "gt", telescope.lsp_type_definitions, bufopts)
    vim.keymap.set("n", "gf", function()
      require("conform").format({
        lsp_format = "fallback",
        timeout_ms = 500,
      })
    end, bufopts)
    -- https://github.com/rmagatti/auto-session/issues/512
    vim.keymap.set("n", "K", function()
      vim.lsp.buf.hover({ border = "rounded", focusable = false })
    end, bufopts)
    vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, bufopts)
    vim.keymap.set("n", "]d", vim.diagnostic.goto_next, bufopts)
  end,

  on_attach = function(client, bufnr)
    vim.o.winborder = "rounded"
    require("plugins.lsp.util").set_mappings()
  end,
}
