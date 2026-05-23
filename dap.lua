local dap = require('dap')
dap.adapters.codelldb = {
  type = "executable",
  command = "/Users/erlendbleivik/.local/share/nvim/mason/packages/codelldb", -- or if not in $PATH: "/absolute/path/to/codelldb"

  -- On windows you may have to uncomment this:
  -- detached = false,
}

dap.adapters.codelldb = {
  type = 'server',
  port = "${port}",
  executable = {
    command = "/Users/erlendbleivik/.local/share/nvim/mason/packages/codelldb", -- or if not in $PATH: "/absolute/path/to/codelldb"
    args = {"--port", "${port}"},

    -- On windows you may have to uncomment this:
    -- detached = false,
  }
}

dap.configurations.c = {
        {
          name = "Launch executable",
          type = "codelldb",
          request = "launch",
          program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
}
