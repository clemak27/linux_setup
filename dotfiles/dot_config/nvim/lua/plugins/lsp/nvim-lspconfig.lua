-- ---------------------------------------- nvim-lspconfig --------------------------------------------------------
return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "barreiroleo/ltex_extra.nvim",
      "https://gitlab.com/schrieveslaach/sonarlint.nvim.git",
      "mosheavni/yaml-companion.nvim",
      {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
          library = {
            "luvit-meta/library",
          },
        },
      },
      {
        "Bilal2453/luvit-meta",
        lazy = true,
      },
      {
        "apple/pkl-neovim",
        lazy = true,
        ft = "pkl",
        build = function()
          require("pkl-neovim").init()
        end,
        config = function()
          vim.g.pkl_neovim = {
            start_command = { "pkl-lsp" },
          }
        end,
      },
      {
        "mrcjkb/rustaceanvim",
        version = "^9",
        lazy = false,
      },
      {
        "AlexandrosAlexiou/kotlin.nvim",
        ft = { "kotlin" },
        dependencies = {
          "stevearc/oil.nvim",
          "folke/trouble.nvim",
        },
        config = function()
          vim.env.KOTLIN_LSP_DIR = vim.fn.glob("/var/home/linuxbrew/.linuxbrew/Caskroom/kotlin-lsp/*/kotlin-server-*")
          require("kotlin").setup({
            inlay_hints = { enabled = true },
            reload_workspace = { on_build_file_save = "always" },
          })
        end,
      },
      {
        "stevearc/overseer.nvim",
        version = "v2.*",
        config = function()
          local overseer = require("overseer")

          overseer.setup({
            task_list = {
              min_height = 14,
            },
          })

          overseer.add_template_hook(nil, function(task_defn, util)
            util.remove_component(task_defn, { "open_output" })
            util.add_component(task_defn, { "open_output", on_start = "always" })
          end)

          vim.api.nvim_create_user_command("OverseerRestartLast", function()
            local task_list = require("overseer.task_list")
            local tasks = overseer.list_tasks({
              status = {
                overseer.STATUS.SUCCESS,
                overseer.STATUS.FAILURE,
                overseer.STATUS.CANCELED,
              },
              sort = task_list.sort_finished_recently,
            })
            if vim.tbl_isempty(tasks) then
              vim.notify("No tasks found", vim.log.levels.WARN)
            else
              local most_recent = tasks[1]
              overseer.run_action(most_recent, "restart")
            end
          end, {})

          local opt = { noremap = true, silent = true }

          vim.api.nvim_set_keymap("n", "<Leader>t", [[<Cmd>OverseerToggle<CR>]], opt)
          vim.api.nvim_set_keymap("n", "<Leader>tr", [[<Cmd>OverseerRun<CR>]], opt)
          vim.api.nvim_set_keymap("n", "<Leader>tR", [[<Cmd>OverseerRestartLast<CR>]], opt)
        end,
      },
      {
        "folke/trouble.nvim",
        config = function()
          require("trouble").setup({})
          local opt = { noremap = true, silent = true }

          vim.api.nvim_set_keymap("n", "<Leader>d", [[<Cmd>Trouble diagnostics toggle<CR>]], opt)
          vim.api.nvim_set_keymap("n", "<Leader>s", [[<Cmd>Trouble lsp_document_symbols toggle<CR>]], opt)
          vim.api.nvim_set_keymap("n", "<Leader>q", [[<Cmd>Trouble quickfix toggle<CR>]], opt)
        end,
      },
      {
        "rachartier/tiny-inline-diagnostic.nvim",
        event = "VeryLazy",
        priority = 1000,
        config = function()
          vim.diagnostic.config({ virtual_text = false })
          require("tiny-inline-diagnostic").setup({
            preset = "powerline",
            hi = {
              background = "#121212",
            },
          })
        end,
      },
      {
        "jmbuhr/otter.nvim",
        dependencies = {
          "nvim-treesitter/nvim-treesitter",
        },
        -- somehow breaks go inlayhints
        -- config = function()
        --   vim.api.nvim_create_augroup("otter_embed", { clear = true })
        --   vim.api.nvim_create_autocmd({ "FileType" }, {
        --     pattern = { "markdown", "toml" },
        --     group = "otter_embed",
        --     callback = function()
        --       require("otter").activate()
        --     end,
        --   })
        -- end,
      },
      {
        "Aietes/esp32.nvim",
        cond = function()
          return vim.uv.fs_stat(vim.fn.getcwd() .. "/sdkconfig")
        end,
        config = function()
          local esp32 = require("esp32")
          vim.lsp.config("clangd", esp32.lsp_config())
          vim.lsp.config("clangd", { filetypes = { "c" } })
          vim.lsp.enable("clangd")
        end,
      },
    },
    config = function()
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
        on_attach = require("plugins.lsp.util").on_attach,
      })

      vim.lsp.config("bacon-ls", {
        cmd = { "bacon-ls" },
        filetypes = { "rust" },
        root_markers = { ".bacon-locations", "Cargo.toml" },
        settings = {
          bacon_ls = {
            backend = "bacon",
          },
        },
      })
      vim.lsp.enable("bacon-ls")

      vim.lsp.config("bashls", { filetypes = { "bash", "sh", "zsh" } })
      vim.lsp.enable("bashls")

      vim.lsp.enable("biome")
      vim.lsp.enable("cssls")
      vim.lsp.enable("dockerls")
      vim.lsp.enable("eslint")
      vim.lsp.enable("golangci_lint_ls")

      vim.lsp.config("gopls", {
        settings = {
          gopls = {
            gofumpt = true,
            ["ui.inlayhint.hints"] = {
              assignVariableTypes = false,
              compositeLiteralFields = false,
              compositeLiteralTypes = false,
              constantValues = false,
              functionTypeParameters = true,
              parameterNames = true,
              rangeVariableTypes = false,
            },
          },
        },
      })
      vim.lsp.inlay_hint.enable(true)
      vim.lsp.enable("gopls")

      vim.lsp.enable("helm_ls")

      -- https://github.com/mason-org/mason.nvim/issues/2105
      -- vim.lsp.enable("gradle_ls")
      vim.lsp.enable("html")
      vim.lsp.enable("jedi_language_server")

      -- this is not 100% correct, but this way jsonls doesn't complain about comments in json5 files
      vim.api.nvim_create_augroup("json5_ft", { clear = true })
      vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
        pattern = "*.json5",
        group = "json5_ft",
        callback = function()
          vim.api.nvim_exec2("set filetype=jsonc", { output = false })
        end,
      })
      vim.lsp.config("jsonls", { filetypes = { "json", "jsonc", "json5" } })
      vim.lsp.enable("jsonls")

      vim.lsp.config("ltex_plus", {
        on_attach = function(client, bufnr)
          vim.o.winborder = "rounded"
          require("plugins.lsp.util").set_mappings()

          require("ltex_extra").setup({
            load_langs = { "en-GB", "de-DE" },
            init_check = true,
            path = os.getenv("HOME") .. "/.ltex",
          })
        end,
      })
      if os.getenv("NVIM_LTEX_ENABLE") == "false" then
        vim.lsp.config("ltex_plus", { filetypes = { "imaginaryFiletype" } })
      end
      vim.lsp.enable("ltex_plus")

      vim.lsp.config("lua_ls", {
        cmd = { "lua-language-server" },
        settings = {
          Lua = {
            telemetry = {
              enable = false,
            },
          },
        },
      })
      vim.lsp.enable("lua_ls")

      vim.lsp.config("mise", {
        cmd = { "mise", "lsp" },
        filetypes = { "toml" },
        root_markers = { "mise.toml", "mise.local.toml" },
      })
      vim.lsp.enable("mise")

      if vim.fn.executable("nixd") == 1 then
        vim.lsp.config("nixd", {
          settings = {
            nixd = {
              diagnostic = {
                suppress = {
                  "sema-escaping-with",
                },
              },
              formatting = {
                command = { "nixfmt" },
              },
            },
          },
        })
        vim.lsp.enable("nixd")
      end

      vim.lsp.enable("openscad_lsp")
      vim.lsp.enable("rumdl")
      vim.lsp.config("rust_analyzer", {
        settings = {
          ["rust-analyzer"] = {
            diagnostics = {
              enable = false,
            },
          },
        },
      })
      vim.lsp.enable("templ")
      vim.lsp.enable("tofu_ls")
      if vim.fn.executable("tailwindcss-language-server") == 1 then
        vim.lsp.enable("tailwindcss")
      end

      vim.lsp.config("tombi", {
        root_dir = function(bufnr, on_dir)
          local name = vim.fs.basename(vim.api.nvim_buf_get_name(bufnr))

          -- ignore mise files
          if name == "mise.toml" or name == "mise.local.toml" then
            return
          end

          -- ignore ~/.config/mise/ etc
          local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
          while dir do
            if vim.fs.basename(dir) == "mise" then
              return
            end

            local parent = vim.fs.dirname(dir)
            if parent == dir then
              break
            end
            dir = parent
          end

          local root = vim.fs.root(bufnr, vim.lsp.config["tombi"].root_markers)
          if root then
            on_dir(root)
          end
        end,
      })
      vim.lsp.enable("tombi")

      vim.lsp.enable("tinymist")
      vim.lsp.enable("ts_ls")
      vim.lsp.enable("vimls")

      vim.lsp.config(
        "yamlls",
        require("yaml-companion").setup({
          lspconfig = {
            settings = {
              yaml = {
                keyOrdering = false,
                editor = {
                  formatOnType = false,
                },
              },
            },
          },
        })
      )
      vim.lsp.enable("yamlls")

      require("sonarlint").setup({
        server = {
          cmd = {
            "sonarlint-language-server",
            "-stdio",
            "-analyzers",
            vim.fn.expand("$MASON/share/sonarlint-analyzers/sonargo.jar"),
            vim.fn.expand("$MASON/share/sonarlint-analyzers/sonarjava.jar"),
          },
        },
        filetypes = {
          "go",
          "java",
        },
      })

      -- customize signs
      vim.diagnostic.config({
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.HINT] = " ",
            [vim.diagnostic.severity.INFO] = " ",
          },
        },
      })
    end,
  },
}
