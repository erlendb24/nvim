local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
    local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
    if vim.v.shell_error ~= 0 then
        error('Error cloning lazy.nvim:\n' .. out)
    end
end ---@diagnostic disable-next-line: undefined-field
vim.opt.rtp:prepend(lazypath)

-- [[ Configure and install plugins ]]
--
--  To check the current status of your plugins, run
--    :Lazy
--
--  You can press `?` in this menu for help. Use `:q` to close the window
--
--  To update plugins you can run
--    :Lazy update
--
-- NOTE: Here is where you install your plugins.

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g["conjure#extract#tree_sitter#enabled"] = false


require('lazy').setup({

    { -- Adds git related signs to the gutter, as well as utilities for managing changes
        'lewis6991/gitsigns.nvim',
        opts = {
            signs = {
                add = { text = '+' },
                change = { text = '~' },
                delete = { text = '_' },
                topdelete = { text = '‾' },
                changedelete = { text = '~' },
            },
        },
    },
    {
	'nvim-treesitter/nvim-treesitter',
	 build = ':TSUpdate',
	 opts = {
	     ensure_installed = { 'c', 'cpp', 'lua', 'markdown', 'markdown_inline', 'scala', 'java', 'scheme', 'racket'},
	     highlight = { enable = true },
	 },

    },
    {
        'MeanderingProgrammer/render-markdown.nvim',
        dependencies = { 'nvim-treesitter/nvim-treesitter', 'echasnovski/mini.nvim' },            -- if you use the mini.nvim suite
        ---@module 'render-markdown'
        ---@type render.md.UserConfig
        opts = {},
    },
    {
        "neovim/nvim-lspconfig",
    },
    {
    	"folke/lazydev.nvim",
   	ft = "lua", -- only load on lua files
  	opts = {
    		library = {
      		-- Load luvit types when the `vim.uv` word is found
      			{ path = "luvit-meta/library", words = { "vim%.uv" } },
		},
        },
    },
    {
        'Zane-/cder.nvim',
    },
    {
        "mrjones2014/smart-splits.nvim",
        lazy = false,
        config = function()
            local ss = require("smart-splits")
            ss.setup({})
            vim.keymap.set("n", "<A-h>", ss.resize_left)
            vim.keymap.set("n", "<A-j>", ss.resize_down)
            vim.keymap.set("n", "<A-k>", ss.resize_up)
            vim.keymap.set("n", "<A-l>", ss.resize_right)
        end,
    },
    {
        'baggiponte/rex-navigator.nvim',
        main = 'rex-navigator',
        lazy = false,
        opts = {}
    },
    {
        "ibhagwan/fzf-lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require('fzf-lua').setup({
                keymap = {
                    builtin = {
                        ['<Esc>'] = 'hide',
                    },
                    fzf = {
                        ['ctrl-c'] = 'abort',
                    },
                },
                winopts = {
                    on_create = function()
                        vim.keymap.set('t', '<Esc>', '<Esc>', { buffer = true, nowait = true })
                    end,
                },
            })            local fzf = require('fzf-lua')
            vim.keymap.set('n', '<leader>ff', fzf.files, { desc = 'Find files' })
            vim.keymap.set('n', '<leader>fs', fzf.live_grep, { desc = 'Find using grep' })
            vim.keymap.set('n', '<leader>fh', fzf.helptags, { desc = 'Help tags' })
            vim.keymap.set('n', '<leader>fm', fzf.manpages, { desc = 'Find man pages' })
            vim.keymap.set('n', '<leader><leader>', fzf.buffers, { desc = 'Find buffers' })
        end,
    },
    {
        "mikavilpas/yazi.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        opts = {},
        keys = {
            { "<leader>fy", function() require("yazi").yazi(nil, vim.fn.expand("~")) end, desc = "Open yazi (home)" },
            { "<leader>fY", "<cmd>Yazi cwd<cr>", desc = "Open yazi (cwd)" },
        },
    },
    {
        'mbbill/undotree'
    },
    {
        "m4xshen/hardtime.nvim",
        lazy = false,
        dependencies = { "MunifTanjim/nui.nvim" },
        opts = {},
    },
    {
	    "Olical/conjure",
	    ft = { "racket", "scheme" },
	    lazy = true,
	    init = function()
            vim.g["conjure#mapping#doc_word"] = false
            vim.g["conjure#extract#tree_sitter#enabled"] = false
            vim.g["conjure#client#scheme#stdio#command"] = "racket"
            vim.g["conjure#client#scheme#stdio#prompt_pattern"] = "> "
            vim.g["conjure#filetype#scheme"] = "conjure.client.scheme.stdio"
	    end,
    },
    {
      "scalameta/nvim-metals",
      ft = { "scala", "sbt", "java" },
      opts = function()
        local metals_config = require("metals").bare_config()
        metals_config.on_attach = function(client, bufnr)
          -- your on_attach function
        end

        return metals_config
      end,
      config = function(self, metals_config)
        local nvim_metals_group = vim.api.nvim_create_augroup("nvim-metals", { clear = true })
        vim.api.nvim_create_autocmd("FileType", {
          pattern = self.ft,
          callback = function()
            require("metals").initialize_or_attach(metals_config)
          end,
          group = nvim_metals_group,
        })
      end
    },
    -- {
    --     "tris203/precognition.nvim",
    --     --event = "VeryLazy",
    --     opts = {
    --         -- startVisible = true,
    --         -- showBlankVirtLine = true,
    --         -- highlightColor = { link = "Comment" },
    --         -- hints = {
    --             --      Caret = { text = "^", prio = 2 },
    --             --      Dollar = { text = "$", prio = 1 },
    --             --      MatchingPair = { text = "%", prio = 5 },
    --             --      Zero = { text = "0", prio = 1 },
    --             --      w = { text = "w", prio = 10 },
    --             --      b = { text = "b", prio = 9 },
    --             --      e = { text = "e", prio = 8 },
    --             --      W = { text = "W", prio = 7 },
    --             --      B = { text = "B", prio = 6 },
    --             --      E = { text = "E", prio = 5 },
    --             -- },
    --             -- gutterHints = {
    --                 --     G = { text = "G", prio = 10 },
    --                 --     gg = { text = "gg", prio = 9 },
    --                 --     PrevParagraph = { text = "{", prio = 8 },
    --                 --     NextParagraph = { text = "}", prio = 8 },
    --                 -- },
    --                 -- disabled_fts = {
    --                     --     "startify",
    --                     -- },
    --     },
    -- },
    {
      -- 'sainnhe/gruvbox-material',
      -- lazy = false,
      -- priority = 1000,
      -- config = function()
      --   -- Optionally configure and load the colorscheme
      --   -- directly inside the plugin declaration.
      --   vim.cmd.colorscheme('gruvbox-material')
      -- end
    },

    -- {
    --   'sainnhe/everforest',
    --   lazy = false,
    --   priority = 1000,
    --   config = function()
    --     vim.g.everforest_background = 'hard'
    --     vim.g.everforest_disable_italic_comment = 1
    --     vim.cmd.colorscheme('everforest')
    --     vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
    --     vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
    --     vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })
    --   end
    -- },
    {
        'sainnhe/gruvbox-material',
        lazy = false,
        priority = 1000,
        config = function()
            vim.g.gruvbox_material_background = 'hard'
            vim.g.gruvbox_material_foreground = 'original'
            vim.g.gruvbox_material_disable_italic_comment = 1
            vim.cmd.colorscheme('gruvbox-material')
        end
    },
    {
        'tpope/vim-fugitive'
    },

    {
        -- NOTE: This plugin needs the dev package for ImageMagick to be
        -- installed. On fedora, that package is named ImageMagick-devel
        '3rd/image.nvim',
        opts = {},
    },

    {
        'echasnovski/mini.nvim',
        version = false,
        init = function()
            require('mini.bufremove').setup()
        end
    },

    {
        'vimpostor/vim-lumen'
    },
    --
    -- {
    --     'nvim-orgmode/orgmode',
    --     config = function()
    --         require('orgmode').setup({
    --             org_agenda_files = { '~/org/*' },
    --             org_default_notes_file = '~/org/org.org',
    --         })
    --     end,
    -- },

    {
        'nvim-lualine/lualine.nvim',
        config = function()
            require('lualine').setup {}
        end,
        dependencies = { 'nvim-tree/nvim-web-devicons' },
    },

    {
        "jay-babu/mason-nvim-dap.nvim",
        "williamboman/mason.nvim",
    },

    { 
        "rcarriga/nvim-dap-ui",
        dependencies = {"mfussenegger/nvim-dap", "nvim-neotest/nvim-nio"} }
    }
    )
vim.cmd.source("~/.config/nvim/conf.lua")
vim.lsp.enable('clangd')
vim.lsp.enable('racket_langserver')
vim.env.MANPATH = "/Users/erlendbleivik/man:" .. (vim.env.MANPATH or "")
