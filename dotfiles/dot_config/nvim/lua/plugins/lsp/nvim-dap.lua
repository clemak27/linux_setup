-- ---------------------------------------- nvim-dap ---------------------------------------------------------
return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "leoluz/nvim-dap-go",
      "mxsdev/nvim-dap-vscode-js",
      "igorlfs/nvim-dap-view",
    },
    ft = { "go", "java" }, -- rust is setup with rustaceanvim
    config = function()
      local dap, dapview = require("dap"), require("dap-view")
      dapview.setup({
        winbar = {
          custom_sections = {},
          controls = {
            enabled = true,
          },
        },
        virtual_text = {
          enabled = true,
        },
        switchbuf = "usetab,uselast",
        auto_toggle = false,
        follow_tab = false,
      })

      dap.listeners.before.attach.dapview_config = function()
        dapview.open()
        require("nvim-tree.view").close()
        require("overseer").close()
      end
      dap.listeners.before.launch.dapview_config = function()
        dapview.open()
        require("nvim-tree.view").close()
        require("overseer").close()
      end
      dap.listeners.before.event_terminated.dapview_config = function()
        dapview.close(true)
      end
      dap.listeners.before.event_exited.dapview_config = function()
        dapview.close(true)
      end

      dap.defaults.fallback.switchbuf = "useopen,uselast"

      -- go
      require("dap-go").setup()

      -- java workaround for debugging more complex tests:
      -- 1. start server with gradle --rerun-tasks test --tests "DemoApplicationTests.contextLoads"
      -- 2. attach DAP
      -- for running other tasks, JdtRefreshDebugConfigs and/or JdtTestClass/NearestMethod
      -- https://github.com/microsoft/vscode-java-test/issues/1045
      local util = require("jdtls.util")
      dap.adapters.java = function(callback)
        util.execute_command({ command = "vscode.java.startDebugSession" }, function(err0, port)
          assert(not err0, vim.inspect(err0))
          callback({
            type = "server",
            host = "127.0.0.1",
            port = port,
          })
        end)
      end
      dap.configurations.java = {
        {
          type = "java",
          request = "attach",
          name = "Java attach",
          hostName = "127.0.0.1",
          port = 5005,
        },
      }

      -- custom signs
      vim.fn.sign_define("DapBreakpoint", { text = "", texthl = "DapBreakpointColor", linehl = "", numhl = "" })
      vim.fn.sign_define("DapBreakpointCondition", { text = "", texthl = "", linehl = "", numhl = "" })
      vim.fn.sign_define("DapLogPoint", { text = "L", texthl = "DapIconColor", linehl = "", numhl = "" })
      vim.fn.sign_define("DapStopped", { text = "", texthl = "DapIconColor", linehl = "", numhl = "" })
      vim.fn.sign_define(
        "DapBreakpointRejected",
        { text = "", texthl = "DapBreakpointColor", linehl = "", numhl = "" }
      )

      local opt = { noremap = true, silent = true }

      -- telescope mappings
      require("telescope").load_extension("dap")
      vim.api.nvim_set_keymap("n", "<Leader>i", [[<Cmd>Telescope dap commands<CR>]], opt)
      vim.api.nvim_set_keymap("n", "<Leader>ic", [[<Cmd>Telescope dap configurations<CR>]], opt)
      vim.api.nvim_set_keymap("n", "<Leader>ib", [[<Cmd>Telescope dap list_breakpoints<CR>]], opt)
      vim.api.nvim_set_keymap("n", "<Leader>iv", [[<Cmd>Telescope dap variables<CR>]], opt)
      vim.api.nvim_set_keymap("n", "<Leader>if", [[<Cmd>Telescope dap frames<CR>]], opt)

      -- dap mappings
      vim.api.nvim_set_keymap("n", "<F5>", [[<Cmd>lua require'dap'.continue()<CR>]], opt)
      vim.api.nvim_set_keymap("n", "<F6>", [[<Cmd>lua require'dap'.step_over()<CR>]], opt)
      vim.api.nvim_set_keymap("n", "<F7>", [[<Cmd>lua require'dap'.step_into()<CR>]], opt)
      vim.api.nvim_set_keymap("n", "<F8>", [[<Cmd>lua require'dap'.step_out()<CR>]], opt)
      vim.api.nvim_set_keymap("n", "<F9>", [[<Cmd>lua require'dap'.toggle_breakpoint()<CR>]], opt)
    end,
  },
  "nvim-telescope/telescope-dap.nvim",
}
