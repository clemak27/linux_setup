return {
  require("plugins.ui.bufferline"),
  require("plugins.ui.catppuccin"),
  require("plugins.ui.gitsigns"),
  require("plugins.ui.lualine"),
  require("plugins.ui.noice"),
  require("plugins.ui.nvim-tree"),
  require("plugins.ui.telescope"),
  require("plugins.ui.treesitter"),

  "nvim-tree/nvim-web-devicons",
  {
    "catgoose/nvim-colorizer.lua",
    config = function()
      require("colorizer").setup({
        options = {
          parsers = {
            css_fn = true,
            names = {
              enable = false,
            },
          },
          display = {
            mode = "virtualtext",
            virtualtext = {
              char = "󰝤",
              position = "before",
              hl_mode = "foreground",
            },
          },
        },
      })
    end,
  },
  {
    "RRethy/vim-illuminate",
    config = function()
      require("illuminate").configure({
        delay = 1000,
        filetypes_denylist = { "NvimTree", "gotmpl" },
      })
    end,
  },
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = {
        enabled = true,
        setup = function(ctx)
          if vim.fn.exists(":NoMatchParen") ~= 0 then
            vim.cmd([[NoMatchParen]])
          end
          Snacks.util.wo(0, { foldmethod = "manual", statuscolumn = "", conceallevel = 0 })
          vim.b.minianimate_disable = true
          vim.schedule(function()
            if vim.api.nvim_buf_is_valid(ctx.buf) then
              vim.bo[ctx.buf].syntax = ctx.ft
            end
            vim.api.nvim_del_augroup_by_name("numbertoggle")
            vim.o.relativenumber = false
          end)
        end,
      },
      indent = {
        enabled = true,
        animate = {
          enabled = false,
        },
      },
      picker = {
        enabled = true,
        win = {
          input = {
            keys = {
              ["<Esc>"] = { "close", mode = { "n", "i" } },
            },
          },
        },
      },
      quickfile = {
        enabled = true,
      },
      styles = {
        lazygit = {
          border = "rounded",
        },
        terminal = {
          border = "rounded",
        },
      },
      terminal = {
        win = {
          position = "float",
        },
      },
      image = {
        doc = {
          enabled = true,
          inline = false,
          float = true,
        },
      },
    },
    keys = {
      {
        "<leader>g",
        function()
          Snacks.lazygit()
        end,
        desc = "lazygit",
      },
      {
        "<leader>`",
        function()
          Snacks.terminal.open()
        end,
        desc = "terminal",
      },
      {
        "<leader>~",
        function()
          Snacks.terminal.open(nil, {
            win = {
              position = "bottom",
              height = 0.3,
            },
          })
        end,
        desc = "bottom terminal",
      },
      {
        "<leader>-",
        function()
          Snacks.terminal.open("yazi")
        end,
        desc = "yazi",
      },
    },
  },
}
