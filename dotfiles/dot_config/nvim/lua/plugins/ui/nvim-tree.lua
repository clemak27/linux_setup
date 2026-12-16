return {
  "nvim-tree/nvim-tree.lua",
  version = "v1",
  config = function()
    vim.api.nvim_create_autocmd({ "BufEnter" }, {
      pattern = "NvimTree*",
      callback = function()
        local api = require("nvim-tree.api")
        local view = require("nvim-tree.view")

        if not view.is_visible() then
          api.tree.open()
        end
      end,
    })

    require("nvim-tree").setup({
      sort_by = "case_sensitive",
      view = {
        adaptive_size = true,
      },
      renderer = {
        group_empty = true,
      },
      filters = {
        dotfiles = false,
      },
      update_focused_file = {
        enable = true,
      },
      actions = {
        change_dir = {
          enable = false,
        },
      },
    })

    local opt = { noremap = true, silent = true }

    local function overseer_panel_is_open()
      for _, win in ipairs(vim.api.nvim_list_wins()) do
        local bufnr = vim.api.nvim_win_get_buf(win)
        if vim.bo[bufnr].filetype == "OverseerList" then
          return true
        end
      end
      return false
    end

    vim.keymap.set("n", "<leader>n", function()
      if overseer_panel_is_open() then
        require("overseer").close()
        require("nvim-tree.api").tree.toggle()
        require("overseer").open({ enter = false })
      else
        require("nvim-tree.api").tree.toggle()
      end
    end, opt)
  end,
}
