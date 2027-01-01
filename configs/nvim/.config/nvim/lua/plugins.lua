local options = { remap = false, silent = true, nowait = true }
local opts = options

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

vim.cmd("packadd nvim.undotree")
vim.keymap.set("n", "<leader>u", require("undotree").open)
vim.cmd("packadd nvim.difftool")

return require('lazy').setup({
    {
        'rebelot/kanagawa.nvim',
        config = function()
            require('kanagawa').setup()
            vim.cmd("colorscheme kanagawa-dragon")
        end
    },

    {
      'supermaven-inc/supermaven-nvim',
      config = function()
        require('supermaven-nvim').setup({})
      end,
    },

    {
		'ThePrimeagen/99',
        config = function()
            require('config.99')
        end,
    },

    {
        'stevearc/oil.nvim',
        ---@module 'oil'
        ---@type oil.SetupOpts
        opts = {},
        -- Optional dependencies
        dependencies = { { "echasnovski/mini.icons", opts = {} } },
        -- dependencies = { "nvim-tree/nvim-web-devicons" }, -- use if you prefer nvim-web-devicons
        -- Lazy loading is not recommended because it is very tricky to make it work correctly in all situations.
        lazy = false,
        config = function()
            require("oil").setup()
        end,
    },

    -- Lualine
    {
        'nvim-lualine/lualine.nvim',
         dependencies = {
             { 'kyazdani42/nvim-web-devicons', opt = true },
             'arkav/lualine-lsp-progress',
            "SmiteshP/nvim-navic",
         },
         config = function() require('config.lualine') end,
     },
    -- Winbar
    {
        "utilyre/barbecue.nvim",
        name = "barbecue",
        version = "*",
        dependencies = {
            "SmiteshP/nvim-navic",
            "kyazdani42/nvim-web-devicons", -- optional dependency
        },
        config = function()
            require('barbecue').setup()
            require('barbecue.ui').toggle(true)
        end,
        -- opts = {
        --     -- configurations go here
        -- },
    },
    -- LSP Status
    {
        'j-hui/fidget.nvim',
        tag = 'legacy',
        config = function() require"fidget".setup() end,
    },


    {
        'lewis6991/gitsigns.nvim',
        dependencies = 'nvim-lua/plenary.nvim',
        config = function() require('config.gitsigns') end,
    },

    {
        'stevearc/dressing.nvim',
        config = function() require('config.dressing') end,
    },

    {
        'nvim-neo-tree/neo-tree.nvim',
         branch = 'v3.x',
         dependencies = {
            'nvim-lua/plenary.nvim',
            'kyazdani42/nvim-web-devicons', -- not strictly required, but recommended
            'MunifTanjim/nui.nvim',
            'mrbjarksen/neo-tree-diagnostics.nvim',
        },
        config = function () require('config.neo-tree') end,
        keys = {
            { '<leader>nn', '<Cmd>Neotree reveal toggle source=filesystem<CR>', opts, desc='Neotree filesystem' },
            { '<leader>nb', '<Cmd>Neotree reveal toggle source=buffers<CR>', opts, desc='Neotree buffers' },
            { '<leader>ng', '<Cmd>Neotree reveal toggle source=git_status<CR>', opts, desc='Neotree git' },
            { '<leader>nd', '<Cmd>Neotree reveal bottom toggle source=diagnostics<CR>', opts, desc='Neotree diagnostics' },
        },
        cmd = 'Neotree',
    },
    {
        "antosha417/nvim-lsp-file-operations",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-neo-tree/neo-tree.nvim",
        },
        config = function()
            require("lsp-file-operations").setup()
        end,
    },
    {
        'stevearc/oil.nvim',
        opts = {},
        -- Optional dependencies
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("oil").setup()
        end,
    },

    -- Telescope
    {
        'nvim-telescope/telescope.nvim',
        dependencies = {
            { 'nvim-lua/plenary.nvim' },
            { 'ThePrimeagen/git-worktree.nvim' }
        },
        config = function() require('config.telescope') end,
        keys = {
            { '<leader>fb', function() require('telescope.builtin').buffers() end, opts, desc='Telescope find buffers' },
            { '<leader>ff', function() require('telescope.builtin').find_files() end, opts, desc='Telescope find files' },
            { '<leader>fg', function() require('telescope.builtin').live_grep() end, opts, desc='Telescope live grep' },
            { '<leader>fh', function() require('telescope.builtin').help_tags() end, opts, desc='Telescope find help' },
            { '<leader>fk', function() require('telescope.builtin').keymaps() end, opts, desc='Telescope find keys' },
            { '<leader>fr', function() require('telescope.builtin').registers() end, opts, desc='Telescope find registers' },
            { '<leader>ww', function() require('telescope').extensions.git_worktree.git_worktrees() end, opts, desc='Worktree open' },
            { '<leader>wc', function() require('telescope').extensions.git_worktree.create_git_worktree() end, opts, desc='Worktree create' },
        },
    },

    'ThePrimeagen/git-worktree.nvim',
    'ThePrimeagen/vim-be-good',

    -- Treesitter
    {
        'nvim-treesitter/nvim-treesitter',
        branch = 'main',
        build = ':TSUpdate',
        -- dependencies = {
        --     -- Neorg
        --     'nvim-neorg/neorg', -- TODO better lazy loading
        --     dependencies = {
        --         {'nvim-lua/plenary.nvim'},
        --         {'vhyrro/neorg-telescope'}
        --     },
        --     config = function() require('config.neorg') end,
        -- },
        config = function() require('config.treesitter') end,
    },

    {
        'nvim-treesitter/nvim-treesitter-textobjects',
        config = function() require('config.treesitter-textobjects') end,
        branch = 'main',
    },

    -- Blood (filetype, indentation and queries are in a subfolder of the compiler repo)
    {
        'anomalyco/blood',
        lazy = false,
        config = function(plugin)
            vim.opt.rtp:append(plugin.dir .. '/editors/nvim')
            vim.cmd('runtime! ftdetect/blood.lua')
        end,
    },

    {
         'sindrets/diffview.nvim',
         dependencies = 'nvim-lua/plenary.nvim'
    },


    -- Neogit
    {
        'TimUntersberger/neogit',
        dependencies = 'nvim-lua/plenary.nvim',
        config = function()
            require('neogit').setup({
                integrations = {
                    diffview = true,
                }
            })
        end,
        keys = {
            { '<leader>gs', function () require("neogit").open() end, opts, desc='Open Neogit' },
        },
        cmd = 'Neogit',
    },

    -- jj.nvim
    {
        'nicolasgb/jj.nvim',
        config = function() require('config.jj') end,
        dependencies = {
            'folke/snacks.nvim',
            'sindrets/diffview.nvim',
        },
    },

    {
        'windwp/nvim-autopairs',
        config = function() require('config.autopairs') end,
    },

    {
        'hrsh7th/nvim-cmp',
        dependencies = {
            { 'hrsh7th/cmp-nvim-lsp', dependencies = 'neovim/nvim-lspconfig' },
            { 'onsails/lspkind-nvim' },
            { 'hrsh7th/cmp-buffer' },
            --{ 'hrsh7th/cmp-vsnip', dependencies = 'hrsh7th/vim-vsnip' },
            { 'hrsh7th/cmp-path' },
            { 'hrsh7th/cmp-calc' },
            { 'hrsh7th/cmp-cmdline' },
            { 'hrsh7th/cmp-emoji' },
            { 'windwp/nvim-autopairs' },
        },
        config = function() require('config.cmp') end,
    },
    'saadparwaiz1/cmp_luasnip',

    -- LSP
    'barreiroleo/ltex-extra.nvim',
    {
        lazy = false,
        'neovim/nvim-lspconfig',
        dependencies = {
            'williamboman/mason.nvim',

            -- lspconfig
            'williamboman/mason-lspconfig.nvim',
            'barreiroleo/ltex-extra.nvim',
            'mfussenegger/nvim-lint',
            {
                'stevearc/conform.nvim',
                opts = {
                    formatters_by_ft = {
                        javascript      = { "oxfmt", "prettier", stop_after_first = true },
                        typescript      = { "oxfmt", "prettier", stop_after_first = true },
                        javascriptreact = { "oxfmt", "prettier", stop_after_first = true },
                        typescriptreact = { "oxfmt", "prettier", stop_after_first = true },
                        json            = { "oxfmt", "prettier", stop_after_first = true },
                        css             = { "prettier" },
                    },
                    formatters = {
                        -- Only use oxfmt when the repo opts in with an oxfmt config.
                        -- Otherwise prettier stays the catch-all fallback.
                        oxfmt = {
                            condition = function(_, ctx)
                                return vim.fs.find(
                                    { ".oxfmtrc.json", ".oxfmtrc.jsonc" },
                                    { path = ctx.dirname, upward = true }
                                )[1] ~= nil
                            end,
                        },
                    },
                },
                keys = {
                    {
                        "<leader>cf",
                        function()
                            require("conform").format({ lsp_format = "fallback" })
                        end,
                        mode = { "n" },
                        desc = "Format Injected Langs",
                    },
                    {
                        "<leader>cf",
                        function()
                            require("conform").format({
                                async = true,
                                lsp_fallback = true,
                                range = { start = vim.fn.getpos("'<"), ["end"] = vim.fn.getpos("'>") },
                            })
                        end,
                        mode = { "v" },
                        desc = "Format Injected Langs",
                    },
                }
            },
        },
        config = function() require('config.mason') end,
    },

    -- Code Action Menu
    {
        'weilbith/nvim-code-action-menu',
        cmd = 'CodeActionMenu',
    },

    -- Toggleterm
    {
        'akinsho/toggleterm.nvim',
        config = function() require('config.toggleterm') end,
    },

    -- Harpoon
    {
        'ThePrimeagen/harpoon',
        dependencies = 'nvim-lua/plenary.nvim',
        config = function() require('config.harpoon') end,
        keys = {
            { "<leader>Ha", function() require('harpoon.mark').add_file() end, opts, desc='Harpoon add file' },
            { "<leader>Hm", function() require('harpoon.ui').toggle_quick_menu() end, opts, desc='Harpoon toggle UI' },
            { '<C-h>', function() require('harpoon.ui').nav_file(1) end, opts, desc='Harpoon move to 1' },
            { '<C-j>', function() require('harpoon.ui').nav_file(2) end, opts, desc='Harpoon move to 2' },
            { '<C-k>', function() require('harpoon.ui').nav_file(3) end, opts, desc='Harpoon move to 3' },
            { '<C-l>', function() require('harpoon.ui').nav_file(4) end, opts, desc='Harpoon move to 4' },
        },
    },

    -- TS Autotag
    {
        'windwp/nvim-ts-autotag',
        dependencies = 'nvim-treesitter/nvim-treesitter',
        config = function() require('config.ts-autotag') end,
    },

    -- Comment
    {
        'numToStr/Comment.nvim',
        config = function() require('config.comment') end,
    },

    {
        'goolord/alpha-nvim',
        dependencies = 'kyazdani42/nvim-web-devicons',
        config = function () require('config.alpha') end,
    },

    -- Lua
    {
        'folke/todo-comments.nvim',
        dependencies = 'nvim-lua/plenary.nvim',
        config = function() require('config.todo-comments') end,
        lazy = false,
        keys = {
            { '<leader>tc', '<Cmd>TodoQuickFix<CR>', desc='TodoComments quickfix' },
            { '<leader>tC', '<Cmd>TodoTelescope<CR>', desc='TodoComments telescope' },
        },
    },

    {
        "folke/trouble.nvim",
        dependencies = "kyazdani42/nvim-web-devicons",
        config = function() require('config.trouble') end,
        keys = {
            {
                "<leader>xx",
                "<cmd>Trouble diagnostics toggle<cr>",
                desc = "Diagnostics (Trouble)",
            },
            {
                "<leader>xX",
                "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
                desc = "Buffer Diagnostics (Trouble)",
            },
            {
                "<leader>cs",
                "<cmd>Trouble symbols toggle focus=false<cr>",
                desc = "Symbols (Trouble)",
            },
            {
                "<leader>cl",
                "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
                desc = "LSP Definitions / references / ... (Trouble)",
            },
            {
                "<leader>xL",
                "<cmd>Trouble loclist toggle<cr>",
                desc = "Location List (Trouble)",
            },
            {
                "<leader>xQ",
                "<cmd>Trouble qflist toggle<cr>",
                desc = "Quickfix List (Trouble)",
            },
        },
        cmd = {
            'Trouble',
        },
    },

    {
        'NvChad/nvim-colorizer.lua',
        config = function() require('config.colorizer') end,
    },
})
