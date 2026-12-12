-- ---------------------------------------- mason --------------------------------------------------------
return {
  {
    "mason-org/mason.nvim",
    dependencies = {
      "WhoIsSethDaniel/mason-tool-installer.nvim",
    },
    config = function()
      require("mason").setup({
        ui = {
          border = "rounded",
        },
      })
      require("mason-tool-installer").setup({
        ensure_installed = {
          -- java
          { "jdtls", version = "1.63.0" }, -- 1.64.0 404s?
          "gradle-language-server",
          "java-debug-adapter",
          "java-test",

          -- other
          "clangd",
          "codelldb",
          "openscad-lsp",
          "sonarlint-language-server",
          "typescript-language-server",
        },
        auto_update = true,
      })
    end,
  },
}
