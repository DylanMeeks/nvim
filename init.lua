vim.cmd([[set mouse=]])          -- mouse is for the weak

vim.opt.guicursor = "a:blinkon0" -- no blink
vim.opt.winborder = "single"

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"

vim.opt.tabstop = 4        -- A TAB character looks like 4 spaces
vim.opt.expandtab = true   -- Pressing the TAB key will insert spaces instead of a TAB character
vim.opt.softtabstop = 4    -- Number of spaces inserted instead of a TAB character
vim.opt.shiftwidth = 4     -- Number of spaces inserted when indenting
vim.opt.smartindent = true -- syntax aware indentations for newline inserts
vim.opt.list = true        -- Shows > and - for tabs and trailing spaces

vim.opt.wrap = false

vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undofile = true
vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"

vim.opt.hlsearch = false
vim.opt.incsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.inccommand = "split"

vim.opt.termguicolors = true

vim.opt.scrolloff = 8
vim.opt.isfname:append("@-@")

vim.opt.updatetime = 50

vim.opt.cursorline = true   -- Horizontal cursor line
vim.opt.cursorcolumn = true -- Vertical cursor line
vim.o.colorcolumn = "80"    -- Vertical line at 80 col

vim.o.complete = ".,o,w,b,u,t"
vim.o.completeopt = "fuzzy,menuone,noinsert,popup"

vim.filetype.plugin = "on"

vim.g.mapleader = " "
vim.keymap.set("n", "<leader>o", ":update<CR> :source<CR>")
-- in visual mode, use J and K to move a selected up and down
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")
-- brings line below current to current line
vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz") -- center screen
vim.keymap.set("n", "<C-u>", "<C-u>zz") -- center screen
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")
vim.keymap.set({ "n", "v", "x" }, "<leader>y", '"+y')
vim.keymap.set("n", "<leader>Y", '"+Y')
vim.keymap.set({ "n", "v", "x" }, "<leader>P", '"+p')
vim.keymap.set({ "n", "v", "x" }, "<leader>d", '"_d')

vim.keymap.set("i", "<C-c>", "<ESC>")
vim.keymap.set("t", "", "") -- map esc to always return to normal mode
vim.keymap.set("t", "", "") -- don't move cursor when <C-o> is done

-- -----------------------------------------------------
-- Plugin manager
-- -----------------------------------------------------
vim.api.nvim_create_autocmd({ "PackChanged" }, {
    callback = function (ev)
        local data = ev.data
        local plugin_name = data.spec.name
        local plugin_path = data.path
        if plugin_name == "LuaSnip" and data.kind == "install" then
            os.execute(string.format("make -C %s install_jsregexp", plugin_path))
            return
        end
        if plugin_name == "nvim-treesitter" then
            vim.cmd([[TSUpdate]])
        end
    end,
})

vim.pack.add({

    -- Better Shell Commands
    { src = "https://github.com/ej-shafran/compile-mode.nvim.git" },

    -- Navigation
    { src = "https://github.com/ThePrimeagen/harpoon",            version = "harpoon2" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
    { src = "https://github.com/stevearc/oil.nvim" },

    -- LSP and formatting
    { src = "https://github.com/stevearc/conform.nvim" },

    -- Color theme
    { src = "https://github.com/blazkowolf/gruber-darker.nvim" },

    -- General deps
    { src = "https://github.com/nvim-telescope/telescope.nvim" }, -- Dep for neogit
    { src = "https://github.com/nvim-lua/plenary.nvim" },         -- Dep for harpoon, neogit, gitlinker
    { src = "https://github.com/MunifTanjim/nui.nvim" },          -- Dep for hunk

    -- VCS
    { src = "https://github.com/lewis6991/gitsigns.nvim" },
    { src = "https://github.com/sindrets/diffview.nvim" }, -- Dep for neogit (optional)
    { src = "https://github.com/NeogitOrg/neogit" },
    { src = "https://github.com/julienvincent/hunk.nvim" },

})

local update_plugins = function ()
    local installed = vim.pack.get()
    local names = {}
    for _, v in ipairs(installed) do
        table.insert(names, v.spec.name)
    end
    vim.pack.update(names)
end
vim.api.nvim_create_user_command(
    "UpdatePlugins",
    update_plugins,
    { desc = "Update plugins installed using built-in package manager" }
)

-- -----------------------------------------------------
-- Undotree
-- -----------------------------------------------------
vim.cmd("packadd nvim.undotree")
vim.keymap.set("n", "<leader>u", require("undotree").open,
               { silent = true, desc = "Undotree" })

-- -----------------------------------------------------
-- Previewer for Typst and Latex
-- -----------------------------------------------------
vim.g.preview = {
    -- typst = { open = { "sioyek", "--new-instance" } },
    typst = true,
    latex = true,
}

-- -----------------------------------------------------
-- Git and jj
-- -----------------------------------------------------
vim.api.nvim_create_user_command("DiffEditor",
                                 function ()
                                     require("hunk").setup()
                                 end, {})
require("gitsigns").setup()
-- require("gitlinker").setup()
require("neogit").setup({})
vim.keymap.set("n", "<leader>gs",
               function ()
                   require("neogit").open()
               end,
               { silent = true, desc = "Neogit" })

-- -----------------------------------------------------
-- compile-mode setup
-- -----------------------------------------------------
--@module "compile-mode"
---@type CompileModeOpts
vim.g.compile_mode = {
    default_command = "make -k ",
    baleia_setup = false,
    bang_expansion = false,
    directory_change_matchers = {},
    error_regexp_table = {},
    error_ignore_file_list = {},
    error_threshold = require("compile-mode").level.WARNING,
    auto_jump_to_first_error = false,
    error_locus_highlight = 500,
    use_diagnostics = false,
    recompile_no_fail = false,
    ask_about_save = true,
    ask_to_interrupt = true,
    buffer_name = "*compilation*",
    time_format = "%a %b %e %H:%M:%S",
    max_lines = nil,
    hidden_output = {},
    environment = nil,
    clear_environment = false,
    input_word_completion = false,
    hidden_buffer = false,
    focus_compilation_buffer = false,
    auto_scroll = true,
    use_circular_error_navigation = false,
    debug = false,
    use_pseudo_terminal = false,
}
vim.keymap.set("n", "<leader>cc", "<CMD>Compile<CR>", { desc = "Emacs like compile command" })

-- -----------------------------------------------------
-- LSP and formatting
-- -----------------------------------------------------
require("conform").setup({
    format_on_save = nil,
    lsp_format = { "fallback" },
    formatters = {
      mdslw = { prepend_args = { "--stdin-filepath", "$FILENAME" } },
    },
    formatters_by_ft = {
        c = { "clang-format", lsp_format = "fallback" },
        cpp = { "clang-format", lsp_format = "fallback" },
        python = { "black", lsp_format = "fallback" },
        rust = { "rustfmt", lsp_format = "fallback" },
        lua = { lsp_format = "first" },
        verilog = { "verible", lsp_format = "fallback" },
        cmake = { "gersemi" },
        toml = { "tombi" },
        nix = { "nixfmt" },
        zig = { "zigfmt" },
        markdown = { "mdformat", "mdslw", "mdsf" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        kdl = { "kdlfmt" },
    },
})
vim.keymap.set("n", "<leader>bf",
               function ()
                   require("conform").format()
               end,
               { desc = "Format using Conform" })

vim.lsp.enable({
    "autotools_ls",
    "bashls",
    "clangd",
    "emmylua_ls",
    -- "lua_ls",
    "marksman",
    "nixd",
    "ruff",
    "tombi",
    "ty",
    -- "svls",
    -- "verible",
    -- "veridian",
    "zls",
    "tinymist",
    "rust_analyzer",
    "gopls",
})

vim.diagnostic.config({
    underline = false,
    virtual_text = false,
    virtual_lines = false,
    signs = false,
    float = false,
    status = false,
    update_in_insert = false,
    severity_sort = false,
    jump = false,
})

local lsp_visuals_enabled = false
vim.keymap.set("n", "<leader>ll",
               function ()
                   if not lsp_visuals_enabled then
                       vim.diagnostic.config({
                           underline = false,
                           virtual_text = false,
                           virtual_lines = false,
                           signs = false,
                           float = false,
                           status = false,
                           update_in_insert = false,
                           severity_sort = false,
                           jump = false,
                       })
                   else
                       -- vim.diagnostic.config({ virtual_text = lsp_visuals_enabled })
                       vim.diagnostic.config({
                           virtual_lines = lsp_visuals_enabled,
                       })
                   end
                   lsp_visuals_enabled = not lsp_visuals_enabled
               end,
               { desc = "Toggle Lsp diagnostics being shown" })

-- -----------------------------------------------------
-- Treesitter
-- -----------------------------------------------------
-- Try and add hledger parser
-- vim.api.nvim_create_autocmd('User', {
--     pattern = 'TSUpdate',
--     callback = function()
--         require('nvim-treesitter.parsers').hledger = {
--             install_info = {
--                 url = 'https://github.com/chrislloyd/tree-sitter-hledger',
--                 -- optional entries:
--                 generate = true,
--                 generate_from_json = true, -- only needed if repo does not contain `src/grammar.json` either
--                 -- queries = 'queries/neovim', -- also install queries from given directory
--             },
--         }
--     end
-- })
-- vim.treesitter.language.register("hledger", { "journal", "j", "hledger", "ledger" })

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("treesitter.setup", {}),
    callback = function (args)
        local buf = args.buf
        local filetype = args.match

        -- need some mechanism to avoid running on buffers that do not
        -- correspond to a language (like oil.nvim buffers), this implementation
        -- checks if a parser exists for the current language
        local language = vim.treesitter.language.get_lang(filetype) or filetype
        if not vim.treesitter.language.add(language) then
            return
        end

        -- Treesitter folding (I generally don't like folding)
        -- vim.wo.foldmethod = 'expr'
        -- vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'

        -- Treesitter highlighting
        vim.treesitter.start(buf, language)

        -- Treesitter indenting
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end,
})

-- -----------------------------------------------------
-- Oil and harpoon
-- -----------------------------------------------------
require("oil").setup({
    columns = {
        "permissions",
        "size",
    },
    view_options = {
        show_hidden = true,
    },
    watch_for_changes = true,
})
vim.keymap.set("n", "<leader>pv", "<CMD>Oil<CR>", { desc = "Open Oil file explorer" })

local harpoon = require("harpoon")
harpoon:setup()

vim.keymap.set("n", "<leader>a",
               function ()
                   harpoon:list():add()
               end,
               { desc = "Add to harpoon" })

vim.keymap.set("n", "<leader>e",
               function ()
                   harpoon.ui:toggle_quick_menu(harpoon:list())
               end,
               { desc = "Toogle harpoon" })

for _, idx in ipairs({ 1, 2, 3, 4, 5, 6, 7, 8, 9 }) do
    vim.keymap.set("n", string.format("<leader>%d", idx),
                   function ()
                       harpoon:list():select(idx)
                   end,
                   { desc = "Open ith member of Harpoon list" })
end
local harpoon_extensions = require("harpoon.extensions")
harpoon:extend(harpoon_extensions.builtins.highlight_current_file())

-- -----------------------------------------------------
-- Colorscheme
-- -----------------------------------------------------
require("gruber-darker").setup({
    bold = true,
    invert = {
        signs = false,
        tabline = false,
        visual = false,
    },
    italic = {
        strings = false,
        comments = false,
        operators = false,
        folds = false,
    },
    undercurl = true,
    underline = true,
})
vim.cmd("colorscheme gruber-darker")

-- -----------------------------------------------------
-- Telescope
-- -----------------------------------------------------
require("telescope").setup({
    defaults = {
        theme = "ivy",
    },
    pickers = {
        find_files = { theme = "ivy" },
        live_grep = { theme = "ivy" },
        buffers = { theme = "ivy" },
        help_tags = { theme = "ivy" },
        man_pages = { theme = "ivy" },
    },
})

local builtin = require("telescope.builtin")
local ivy = require("telescope.themes").get_dropdown({})
vim.keymap.set("n", "<leader>fd", builtin.find_files, { desc = "Telescope find files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope live grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Telescope buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Telescope help tags" })
vim.keymap.set("n", "<leader>fm", builtin.man_pages, { desc = "Telescope man pages" })

-- -----------------------------------------------------
-- LuaSnip
-- -----------------------------------------------------
-- https://ejmastnak.com/tutorials/vim-latex/luasnip/
--[[
require("luasnip").setup({ enable_autosnippets = true })
require("luasnip.loaders.from_lua").load({
    paths = vim.fn.stdpath("config") .. "/snippets",
})
local ls = require("luasnip")
vim.keymap.set({ "i", "s" }, "<C-e>", function ()
                   ls.expand_or_jump(1)
               end,
               { silent = true })
vim.keymap.set({ "i", "s" }, "<C-J>", function ()
                   ls.jump(1)
               end,
               { silent = true })
vim.keymap.set({ "i", "s" }, "<C-K>", function ()
                   ls.jump(-1)
               end,
               { silent = true })
--]]

-- -----------------------------------------------------
-- Statusline
-- -----------------------------------------------------
---Show attached LSP clients in `[name1, name2]` format.
---Long server names will be modified. For example, `lua-language-server` will be shorten to `lua-ls`
---Returns an empty string if there aren't any attached LSP clients.
---@return string
local function lsp_status()
    local attached_clients = vim.lsp.get_clients({ bufnr = 0 })
    if #attached_clients == 0 then
        return ""
    end
    local names = vim.iter(attached_clients)
        :map(function (client)
            local name = client.name:gsub("language.server", "ls")
            return name
        end)
        :totable()
    return "[" .. table.concat(names, ", ") .. "]"
end

function _G.statusline()
    return table.concat({
                            "%f",
                            "%h%w%m%r",
                            "%=",
                            lsp_status(),
                            " %-14(%l,%c%V%)",
                            "%P",
                        }, " ")
end

vim.o.statusline = "%{%v:lua._G.statusline()%}"


-- -----------------------------------------------------
-- UI 2
-- -----------------------------------------------------
require("vim._core.ui2").enable({
    enable = true, -- Whether to enable or disable the UI.
    msg = {      -- Options related to the message module.
        ---@type 'cmd'|'msg' Default message target, either in the
        ---cmdline or in a separate ephemeral message window.
        ---@type string|table<string, 'cmd'|'msg'|'pager'> Default message target
        ---or table mapping |ui-messages| kinds and triggers to a target.
        targets = "cmd",
        cmd = {       -- Options related to messages in the cmdline window.
            height = 0.5, -- Maximum height while expanded for messages beyond 'cmdheight'.
        },
        dialog = {    -- Options related to dialog window.
            height = 0.5, -- Maximum height.
        },
        msg = {       -- Options related to msg window.
            height = 0.5, -- Maximum height.
            timeout = 4000, -- Time a message is visible in the message window.
        },
        pager = {     -- Options related to message window.
            height = 1, -- Maximum height.
        },
    },
})

-- -----------------------------------------------------
-- Other files
-- -----------------------------------------------------
require("autocmds")

-- -----------------------------------------------------
-- Neovide specific config
-- -----------------------------------------------------
if vim.g.neovide then
    vim.o.guifont = "Sarasa Mono SC,Symbols Nerd Font Mono:h10"
    vim.g.neovide_cursor_animation_length = 0
    vim.g.neovide_cursor_animate_in_insert_mode = false
    vim.g.neovide_cursor_animate_command_line = false
    vim.g.neovide_scroll_animation_far_lines = 0
    vim.g.neovide_scroll_animation_length = 0
end
