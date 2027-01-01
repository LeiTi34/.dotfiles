local tsparsers = require('nvim-treesitter.parsers')
if not tsparsers then return end

-- local parser_configs = tsparsers.get_parser_configs()

-- parser_configs.norg = {
--     install_info = {
--         url = "https://github.com/nvim-neorg/tree-sitter-norg",
--         files = { "src/parser.c", "src/scanner.cc" },
--         branch = "main"
--     },
-- }
--
-- parser_configs.norg_meta = {
--     install_info = {
--         url = "https://github.com/nvim-neorg/tree-sitter-norg-meta",
--         files = { "src/parser.c" },
--         branch = "main"
--     },
-- }
--
-- parser_configs.norg_table = {
--     install_info = {
--         url = "https://github.com/nvim-neorg/tree-sitter-norg-table",
--         files = { "src/parser.c" },
--         branch = "main"
--     },
-- }

local ts = require('nvim-treesitter')
if not ts then return end

ts.setup()

vim.api.nvim_create_autocmd('User', {
    pattern = 'TSUpdate',
    callback = function()
        require('nvim-treesitter.parsers').blood = {
            install_info = { url = 'https://github.com/anomalyco/tree-sitter-blood' },
        }
    end,
})

vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
        -- Enable treesitter highlighting and disable regex syntax
        pcall(vim.treesitter.start)
        -- Blood's plugin brings its own indentation and fold queries
        if args.match == 'blood' then
            vim.wo[0][0].foldmethod = 'expr'
            vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
            vim.wo[0][0].foldlevel = 99
            return
        end
        -- Enable treesitter-based indentation
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end,
})

local ok, treesitter = pcall(require, "nvim-treesitter")
if not ok then return end

local ensureInstalled = {
  "c", "lua", "rust", "c", "cpp", "python", "java", "javascript", "typescript", "latex", "make", "nix",
  "php", "query", "r", "scss", "yaml", "json", "html", "css",
  "toml", "vue", "svelte", "ql", "bibtex", "bash", "cmake", "vim", "systemverilog", "comment",
  "markdown", "markdown_inline", "blood"
}

local alreadyInstalled = treesitter.get_installed()
local parsersToInstall = vim.iter(ensureInstalled)
    :filter(function(parser)
      return not vim.tbl_contains(alreadyInstalled, parser)
    end)
    :totable()

ts.install(parsersToInstall)

