-- 'Dumb' config, so that i can :source without it complaining
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop  = 4
vim.opt.smartindent = true
vim.opt.smarttab = true
vim.opt.timeout = false

vim.opt.hlsearch = true
vim.opt.showmode = false

vim.opt.title = true
vim.opt.titlestring = "%t"

vim.opt.wrap = false
vim.opt.breakindent = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.colorcolumn = '81'
vim.opt.scrolloff = 5
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

vim.opt.cindent = true
vim.opt.cinoptions = 's,e0,n0,f0,{0,}0,^0,L-1,:s,=s,l0,b0,gs,hs,N0,E0,ps,ts,is,+0, c3,C0,/0,(0,us,U1,w1,W0,k0,m0,j0,J0,)20,*70,#0,P0'
vim.opt.cinkeys = '0{,0},0),0],:,0#,!^F,o,O,e'

vim.opt.undofile = true

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.list = true
vim.opt.encoding = 'utf-8'
vim.opt.confirm = true

vim.opt.splitright = true
vim.opt.splitbelow = false

vim.schedule(function()
    vim.opt.clipboard = 'unnamedplus'
end)

-- Restore cursor position (stack overflow)
vim.api.nvim_create_autocmd('BufRead', { callback = function(opts)
    vim.api.nvim_create_autocmd('BufWinEnter', {
        once = true,
        buffer = opts.buf,
        callback = function()
            local ft = vim.bo[opts.buf].filetype
            local last_known_line = vim.api.nvim_buf_get_mark(opts.buf, '"')[1]
            if
                not (ft:match('commit') and ft:match('rebase'))
                and last_known_line > 1
                and last_known_line <= vim.api.nvim_buf_line_count(opts.buf)
                then
                    vim.api.nvim_feedkeys([[g`"]], 'nx', false)
                end
            end,
        })
    end,
})

vim.api.nvim_create_autocmd('FileType', {
    pattern = { "help", "fugitive", "man" },
    command = "wincmd L"
})

vim.api.nvim_create_autocmd('FileType', {
    pattern = "md",
    command = "TSEnable highlight"
})

vim.api.nvim_create_autocmd({ "VimEnter", "VimResume" }, {
  callback = function()
    io.stdout:write("\x1b]1337;SetUserVar=IS_NVIM=MQo\007")
  end,
})
vim.api.nvim_create_autocmd({ "VimLeave", "VimSuspend" }, {
  callback = function()
    io.stdout:write("\x1b]1337;SetUserVar=IS_NVIM\007")
  end,
})

-- Clear highlights on search when pressing <Esc> in normal mode
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

--  Use CTRL+<hjkl> to switch between windows
local function move(vim_dir, kitty_dir)
  return function()
    local win = vim.api.nvim_get_current_win()
    vim.cmd('wincmd ' .. vim_dir)
    -- if the window didn't change, we were at the edge: hand off to kitty
    if vim.api.nvim_get_current_win() == win and vim.env.KITTY_LISTEN_ON then
      vim.system({
        'kitten', '@', '--to', vim.env.KITTY_LISTEN_ON,
        'focus-window', '--match', 'neighbor:' .. kitty_dir,
      })
    end
  end
end

vim.keymap.set('n', '<C-h>', move('h', 'left'),   { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-j>', move('j', 'bottom'), { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', move('k', 'top'),    { desc = 'Move focus to the upper window' })
vim.keymap.set('n', '<C-l>', move('l', 'right'),  { desc = 'Move focus to the right window' })


vim.keymap.set('n', '<leader>j', "<cmd>tabnext<CR>", { desc = 'Go to next tab' })
vim.keymap.set('n', '<leader>k', "<cmd>tabprev<CR>", { desc = 'Go to previous tab' })

vim.keymap.set('n', '<leader>qo', '<cmd>only<CR>', { desc = 'Close all other windows' })

vim.keymap.set('n', '<leader>qq', require("mini.bufremove").delete, { desc = 'Delete buffer' })

vim.keymap.set('n', '<leader>fc', function()
    require("telescope.builtin").find_files { cwd = vim.fn.stdpath 'config' }
end, { desc = 'Search config files' })

-- vim.keymap.set('n', '<leader>nn', function()
--     require("telescope.builtin").find_files { cwd = "~/org" }
-- end, { desc = 'Open project notes'})

vim.keymap.set('n', '<leader>;', vim.cmd.tabnew, { desc = 'Create new tab' })
vim.keymap.set('n', '<leader>:', vim.cmd.tabclose, { desc = 'Create new tab' })
-- map <leader><Enter> in normal mode to: save, keep only current window,
-- run :make, open quickfix, jump to first quickfix entry, move qf to far
-- right then go back to the previous window.
vim.keymap.set("n", "<leader><CR>", function()
  vim.cmd("write")      -- :w
  vim.cmd("only")       -- :only
  vim.cmd("make")       -- :make
  vim.cmd("copen")      -- :copen
  vim.cmd("cfirst")     -- jump to the first quickfix entry (replaces the extra <CR><CR>)
  vim.cmd("wincmd L")   -- move the quickfix window to the far right (<C-W>L)
  vim.cmd("wincmd h")   -- go to the left window (<C-W>h)
end, { noremap = true, silent = true, desc = "Save, make, open quickfix and arrange windows" })--
-- <leader>t: save, keep only current window, run :make todo, open quickfix,
-- jump to first entry, move quickfix to far right, then go back left.
vim.keymap.set("n", "<leader>t", function()
  vim.cmd("write")          -- :w
  vim.cmd("only")           -- :only
  vim.cmd("make todo")      -- :make todo
  vim.cmd("copen")          -- :copen
  vim.cmd("cfirst")         -- jump to first quickfix entry (replaces extra <CR><CR>)
  vim.cmd("wincmd L")       -- <C-W>L
  vim.cmd("wincmd h")       -- <C-W>h
end, { noremap = true, silent = true, desc = "Make (todo), open quickfix and arrange windows" })

-- <leader>n: :cn (next quickfix entry)
vim.keymap.set("n", "<leader>n", function()
  vim.cmd("cn")
end, { noremap = true, silent = true, desc = "Go to next quickfix entry (:cn)" })

-- <leader>p: :cp (previous quickfix entry)
vim.keymap.set("n", "<leader>p", function()
  vim.cmd("cp")
end, { noremap = true, silent = true, desc = "Go to previous quickfix entry (:cp)" })
--
--
local dap_ok, dap = pcall(require, "dap")
if not (dap_ok) then
  print("nvim-dap not installed!")
  return
end
 
require('dap').set_log_level('INFO') -- Helps when configuring DAP, see logs with :DapShowLog
 
local dap = require('dap')
dap.adapters.codelldb = {
  type = "executable",
  command = "/Users/erlendbleivik/.local/share/nvim/mason/packages/codelldb/extension/adapter/codelldb", -- or if not in $PATH: "/absolute/path/to/codelldb"

  -- On windows you may have to uncomment this:
  -- detached = false,
}

dap.configurations.c = {
    {
        type = 'codelldb',
        request = 'launch',
        program = function()
            return vim.fn.input('Path to executable: ', vim.fn.getcwd()..'/', 'file')
        end,
        --program = '${fileDirname}/${fileBasenameNoExtension}',
        cwd = '${workspaceFolder}',
        terminal = 'integrated'
    }
}
local dap_ui_ok, ui = pcall(require, "dapui")
if not (dap_ok and dap_ui_ok) then
  require("notify")("dap-ui not installed!", "warning")
  return
end
 
ui.setup({
  icons = { expanded = "▾", collapsed = "▸" },
  mappings = {
    open = "o",
    remove = "d",
    edit = "e",
    repl = "r",
    toggle = "t",
  },
  expand_lines = vim.fn.has("nvim-0.7"),
  layouts = {
    {
      elements = {
        "scopes",
      },
      size = 0.3,
      position = "right"
    },
    {
      elements = {
        "repl",
        "breakpoints"
      },
      size = 0.3,
      position = "bottom",
    },
  },
  floating = {
    max_height = nil,
    max_width = nil,
    border = "single",
    mappings = {
      close = { "q", "<Esc>" },
    },
  },
  windows = { indent = 1 },
  render = {
    max_type_length = nil,
  },
})

local dap_ok, dap = pcall(require, "dap")
local dap_ui_ok, ui = pcall(require, "dapui")
 
if not (dap_ok and dap_ui_ok) then
  require("notify")("nvim-dap or dap-ui not installed!", "warning") -- nvim-notify is a separate plugin, I recommend it too!
  return
end
 
vim.api.nvim_create_user_command('Lman', function(opts)
    local word = opts.args
    if word == "" then
        word = vim.fn.expand("<cword>")
    end

    -- 1. Husk å sjekke at stien din stemmer:
    local base_dir = "/Users/erlendbleivik/man"

    -- 2. Finn riktig Linux-fil
    local handle = io.popen('find "' .. base_dir .. '" -type f -name "' .. word .. '.[1-8]*" | head -n 1')
    local file_path = handle:read("*a"):gsub("%s+", "")
    handle:close()

    if file_path == "" then
        print("Kunne ikke finne Linux-manualen for: " .. word)
        return
    end

    -- 3. Åpne et nytt vertikalt vindu
    vim.cmd('vnew')
    local buf = vim.api.nvim_get_current_buf()

    -- 4. Generer tradisjonell man-tekst (vi fjerner ANSI og bruker standard groff-formatering)
    local cmd = 'groff -t -Tutf8 -mandoc -mtty-char "' .. file_path .. '"'
    local lines = {}
    local p = io.popen(cmd)
    for line in p:lines() do
        table.insert(lines, line)
    end
    p:close()

    -- 5. Skriv linjene til bufferen
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

    -- 6. Tving Neovims innebygde man-sider-plugin til å rense og fargelegge bufferen
    vim.bo[buf].filetype = 'man'
    
    -- Kjører Neovims skjulte rense-kommando som gjør fet/understreket tekst om til farger
    vim.cmd('silent! Man!')

    -- 7. Lås bufferen så den ikke kan redigeres ved et uhell
    vim.bo[buf].buftype = 'nofile'
    vim.bo[buf].bufhidden = 'hide'
    vim.bo[buf].swapfile = false
    vim.bo[buf].modifiable = false
end, { nargs = '?' })

-- Snarvei: Trykk <leader>m over et ord for å kjøre kommandoen
vim.keymap.set('n', '<leader>m', ':Lman<CR>', { silent = true })

vim.fn.sign_define('DapBreakpoint', { text = '🐞' })
 
-- Start debugging session
vim.keymap.set("n", "<localleader>ds", function()
  dap.continue()
  ui.toggle({})
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-w>=", false, true, true), "n", false) -- Spaces buffers evenly
end)
 
-- Set breakpoints, get variable values, step into/out of functions, etc.
vim.keymap.set("n", "<localleader>dl", require("dap.ui.widgets").hover)
vim.keymap.set("n", "<localleader>dc", dap.continue)
vim.keymap.set("n", "<localleader>db", dap.toggle_breakpoint)
vim.keymap.set("n", "<localleader>dn", dap.step_over)
vim.keymap.set("n", "<localleader>di", dap.step_into)
vim.keymap.set("n", "<localleader>do", dap.step_out)
vim.keymap.set("n", "<localleader>dC", function()
  dap.clear_breakpoints()
  require("notify")("Breakpoints cleared", "warn")
end)
 
-- Close debugger and clear breakpoints
vim.keymap.set("n", "<localleader>de", function()
  dap.clear_breakpoints()
  ui.toggle({})
  dap.terminate()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-w>=", false, true, true), "n", false)
  require("notify")("Debugger session ended", "warn")
end)

-- vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
-- vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
-- vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })
-- vim.api.nvim_set_hl(0, "LineNrAbove", { fg = "#54546d" })
-- vim.api.nvim_set_hl(0, "LineNrBelow", { fg = "#54546d" })
-- vim.api.nvim_set_hl(0, "LineNr", { fg = "#727169" })
-- vim.api.nvim_set_hl(0, "GitSignsAdd", { fg = "#76946a", bg = "none" })
-- vim.api.nvim_set_hl(0, "GitSignsChange", { fg = "#7a9ec2", bg = "none" })
-- vim.api.nvim_set_hl(0, "GitSignsDelete", { fg = "#c34043", bg = "none" })
-- vim.api.nvim_set_hl(0, "SignColumn", { bg = "#1f1f28" })
vim.g.gruvbox_material_background = 'hard'
vim.g.gruvbox_material_foreground = 'original'

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = args.buf, silent = true })
  end,
})
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "racket", "scheme" },
    callback = function()
        vim.keymap.set("n", "<localleader>rs", function()
            require("conjure.client")["restart"]()
        end, { buffer = true, desc = "Restart Conjure REPL" })
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "racket",
    callback = function()
        vim.defer_fn(function()
            vim.keymap.set("n", "<localleader>eb", function()
                vim.cmd("split | terminal racket " .. vim.fn.expand("%"))
            end, { buffer = true, desc = "Run racket file", nowait = true })
        end, 150)
    end,
})
