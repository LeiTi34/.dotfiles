local util = require("lspconfig.util")
local navic = require("nvim-navic")
local capabilities = require('cmp_nvim_lsp').default_capabilities()

vim.g.navic_silence = true

-- Mappings.
local opts = { noremap=true, silent=true }
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, opts)
vim.keymap.set('n', '[d', function() vim.diagnostic.jump({ count = -1, float = true }) end, opts)
vim.keymap.set('n', ']d', function() vim.diagnostic.jump({ count = 1, float = true }) end, opts)
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, opts)

local on_attach = function(client, bufnr)
    if client.server_capabilities.documentSymbolProvider then
        navic.attach(client, bufnr)
    end

    local bufopts = { noremap=true, silent=true, buffer=bufnr }

    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, bufopts)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, bufopts)
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, bufopts)
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, bufopts)
    vim.keymap.set('n', '<C-s>', vim.lsp.buf.signature_help, bufopts)
    vim.keymap.set('n', '<leader>wa', vim.lsp.buf.add_workspace_folder, bufopts)
    vim.keymap.set('n', '<leader>wr', vim.lsp.buf.remove_workspace_folder, bufopts)
    vim.keymap.set('n', '<leader>wl', function() print(vim.inspect(vim.lsp.buf.list_workspace_folders())) end, bufopts)
    vim.keymap.set('n', '<leader>D', vim.lsp.buf.type_definition, bufopts)
    vim.keymap.set('n', '<leader>rr', vim.lsp.buf.rename, bufopts)
    vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, bufopts)
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, bufopts)
    vim.keymap.set('n', '<leader>fc', function() vim.lsp.buf.format({async = true}) end, bufopts)
end

vim.diagnostic.config({
    virtual_text = true,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.INFO] = "󰋼 ",
            [vim.diagnostic.severity.HINT] = "󰌵 ",
        },
        numhl = {
            [vim.diagnostic.severity.ERROR] = "",
            [vim.diagnostic.severity.WARN] = "",
            [vim.diagnostic.severity.HINT] = "",
            [vim.diagnostic.severity.INFO] = "",
        },
    },
})

-- Sumneko Lua
local runtime_path = vim.split(package.path, ';')
table.insert(runtime_path, "lua/?.lua")
table.insert(runtime_path, "lua/?/init.lua")

-- Enable snippet support
capabilities.textDocument.completion.completionItem.snippetSupport = true

-- Configure all servers using vim.lsp.config
vim.lsp.config('texlab', {
    on_attach = on_attach,
    capabilities = capabilities,
    settings = {
        texlab = {
            auxDirectory = ".",
            bibtexFormatter = "texlab",
            build = {
                args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
                executable = "latexmk",
                forwardSearchAfter = false,
                onSave = false
            },
            chktex = {
                onEdit = false,
                onOpenAndSave = false
            },
            diagnosticsDelay = 300,
            formatterLineLength = 80,
            forwardSearch = {
                args = {}
            },
            latexFormatter = "latexindent",
            latexindent = {
                modifyLineBreaks = false
            }
        }
    }
})

vim.lsp.config('emmet_ls', {
    on_attach = on_attach,
    capabilities = capabilities,
    flags = { debounce_text_changes = 150 }
})

vim.lsp.config('cssls', {
    on_attach = on_attach,
    capabilities = capabilities,
    flags = { debounce_text_changes = 150 }
})

vim.lsp.config('angularls', {
    root_dir = util.root_pattern('angular.json'),
})

vim.lsp.config('vtsls', {
    on_attach = on_attach,
    capabilities = capabilities,
    settings = {
        -- Use the project's TypeScript so tsconfig "plugins"
        -- (e.g. @effect/language-service) resolve from project node_modules
        vtsls = { autoUseWorkspaceTsdk = true },
        -- Fallback: let the bundled tsserver probe project node_modules for plugins
        typescript = { tsserver = { pluginPaths = { "./node_modules" } } },
    },
})

vim.lsp.config('lua_ls', {
    settings = {
        Lua = {
            runtime = {
                version = 'LuaJIT',
                path = runtime_path,
            },
            diagnostics = {
                globals = {'vim'},
            },
            workspace = {
                library = vim.api.nvim_get_runtime_file("", true),
            },
            telemetry = {
                enable = false,
            },
        },
    },
})

local connections = {}

if vim.env.POSTGRES_CONNECTION_STRING ~= nil then
    connections = {
        {
            driver = 'postgresql',
            dataSourceName = vim.env.POSTGRES_CONNECTION_STRING
        }
    }
end

vim.lsp.config('sqlls', {
    on_attach = on_attach,
    capabilities = capabilities,
    flags = { debounce_text_changes = 150 },
    settings = {
        sqlls = {
            connections = connections
        }
    }
})

vim.lsp.config('blood', {
    on_attach = on_attach,
    capabilities = capabilities,
    cmd = { 'blood', 'lsp' },
    filetypes = { 'blood' },
    root_dir = function(bufnr, on_dir)
        local name = vim.api.nvim_buf_get_name(bufnr)
        -- workspace.blood first, so workspace members attach at the workspace root
        local root = vim.fs.root(name, 'workspace.blood')
            or vim.fs.root(name, 'package.blood')
            or vim.fs.root(name, '.git')
        if root then on_dir(root) end
    end,
})
-- Not in Mason; the binary comes from modules/features/blood.nix
if vim.fn.executable('blood') == 1 then
    vim.lsp.enable('blood')
end

require('mason-lspconfig').setup({
    -- ts_ls (typescript-language-server) is still installed in Mason;
    -- exclude it so it doesn't attach alongside vtsls
    automatic_enable = { exclude = { 'ts_ls' } },
    ensure_installed = {
        'angularls',
        'vtsls',
        'cssls',
        'cssmodules_ls',
        'dockerls',
        'emmet_ls',
        'gopls',
        'html',
        'jsonls',
        'pyright',
        'rust_analyzer',
        'sqlls',
        'lua_ls',
        'texlab',
        'lemminx',
    },
    automatic_installation = true,
})
