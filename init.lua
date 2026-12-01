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

    -- Misc
    -- { src = "https://github.com/uhs-robert/sshfs.nvim" }, -- cool fs mount over ssh
    -- { src = "https://github.com/meznaric/key-analyzer.nvim.git" }, -- show what keys are used
    -- { src = "https://github.com/ThePrimeagen/vim-be-good.git" }, -- fun learning game

    -- Snippets
    -- { src = "https://github.com/L3MON4D3/LuaSnip" },

    -- Better Shell Commands
    -- { src = "https://github.com/juniorsundar/cling.nvim" },
    { src = "https://github.com/ej-shafran/compile-mode.nvim.git" },

    -- Navigation
    { src = "https://github.com/ThePrimeagen/harpoon",            version = "harpoon2" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
    { src = "https://github.com/stevearc/oil.nvim" },

    -- LSP and formatting
    { src = "https://github.com/mason-org/mason.nvim",            version = "v2.2.1" },
    { src = "https://github.com/stevearc/conform.nvim" },

    -- Color theme
    { src = "https://github.com/blazkowolf/gruber-darker.nvim" },

    -- General deps
    { src = "https://github.com/nvim-telescope/telescope.nvim" }, -- Dep for neogit
    { src = "https://github.com/nvim-lua/plenary.nvim" },         -- Dep for harpoon, neogit, gitlinker
    { src = "https://github.com/MunifTanjim/nui.nvim" },          -- Dep for hunk

    -- VCS
    { src = "https://github.com/sindrets/diffview.nvim" }, -- Dep for neogit (optional)
    -- { src = "https://github.com/ruifm/gitlinker.nvim" },
    { src = "https://github.com/NeogitOrg/neogit" },
    { src = "https://github.com/lewis6991/gitsigns.nvim" },
    { src = "https://github.com/julienvincent/hunk.nvim" },

    -- preview for typst, latex, etc.
    -- { src = "https://github.com/chomosuke/typst-preview.nvim" },
    -- { src = "https://github.com/barrettruth/preview.nvim" },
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
-- KeyAnalyzer to show keymaps
-- -----------------------------------------------------
-- require("key-analyzer").setup({ promotion = false })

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
-- Cling setup and JJ setup
-- -----------------------------------------------------
--[[
local function strip_ansi(str)
    return str:gsub("\27%[[0-9;]*m", "")
end

local function get_file_from_line(line)
    local clean = strip_ansi(line)
    local file = clean:match("^Modified regular file (.*):$")
    if file then
        return file, "Modified"
    end
    file = clean:match("^Added regular file (.*):$")
    if file then
        return file, "Added"
    end
    file = clean:match("^Removed regular file (.*):$")
    if file then
        return file, "Removed"
    end
    file = clean:match("^Renamed .* to (.*):$")
    if file then
        return file, "Renamed"
    end
    local _, b = clean:match("^diff %-%-git a/(.*) b/(.*)")
    if b then
        return b, "Git Diff"
    end
    return nil
end

local function populate_quickfix(buf)
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local qf_list = {}
    local current_file = nil
    local current_type = nil
    local last_was_gap = true

    for _, raw_line in ipairs(lines) do
        local line = strip_ansi(raw_line)
        local file, type = get_file_from_line(line)

        if file then
            current_file = vim.trim(file)
            current_type = type
            last_was_gap = true
        elseif line:match("^%s*%.%.%.%s*$") then
            last_was_gap = true
        elseif current_file then
            local old, new = line:match("^%s*([0-9]*)%s+([0-9]*):")
            if old or new then
                if last_was_gap then
                    local lnum = tonumber(new) or tonumber(old) or 1
                    local text = line:sub((line:find(":") or 0) + 1)
                    table.insert(qf_list, {
                        filename = current_file,
                        lnum = lnum,
                        text = string.format("[%s] %s", current_type or "Change", vim.trim(text)),
                    })
                    last_was_gap = false
                end
            end
        end
    end

    if #qf_list > 0 then
        vim.fn.setqflist(qf_list, "r")
        vim.notify("Quickfix populated with " .. #qf_list .. " entries", vim.log.levels.INFO)
        vim.cmd("copen")
    else
        vim.notify("No file headers or hunks found", vim.log.levels.WARN)
    end
end


require("cling").setup({
    wrappers = {
        {
            binary = "jj",
            command = "JJ",
            completion_cmd = "jj util completion bash",
            keymaps = function (buf)
                vim.keymap.set("n", "<C-q>",
                               function ()
                                   populate_quickfix(buf)
                               end,
                               { buffer = buf, silent = true, desc = "JJ: Move diffs to quickfix" })
            end,
        },
    },
})

vim.keymap.set("n", "<leader>cc", "<CMD>Cling<CR>", { desc = "Emacs like compile command" })
--]]

-- -----------------------------------------------------
-- compile-mode setup
-- -----------------------------------------------------
--@module "compile-mode"
---@type CompileModeOpts
vim.g.compile_mode = {
    -- The string to show in the compile prompt as a default.
    -- For an empty prompt, you can use:
    -- default_command = "",
    -- To use different defaults based on filetype, you can use a table:
    -- default_command = {
    --   python = "python %",
    --   lua = "lua %",
    --   javascript = "bun %",
    --   typescript = "bun %",
    --   c = "cc -o %:r % && ./%:r",
    --   cpp = "cc -std=c++23 -o %:r % && ./%:r",
    --   java = "javac % && java %:r",
    --   go = "go run %",
    -- },
    -- A function which returns the default command string is also supported:
    -- default_command = function()
    --   local filetype = vim.bo.filetype
    --   if filetype == "python" then
    --     return "python %"
    --   else
    --     return "make -k "
    --   end
    -- end,
    -- :h compile_mode.default_command
    default_command = "make -k ",
    -- Use `baleia` for parsing ANSI escape codes in the output.
    -- :h compile_mode.baleia_setup
    baleia_setup = false,
    -- Expand commands, like `:!` (e.g. `:Compile echo %`)
    -- :h compile_mode.bang_expansion
    bang_expansion = false,
    -- Configure additional entering/leaving directory regexes.
    -- :h compile-mode.directory_change_matchers
    directory_change_matchers = {},
    -- Configure additional error regexes.
    -- :h compile-mode-errors
    error_regexp_table = {},
    -- List of filename regexes to ignore errors from.
    -- :h compile-mode.error_ignore_file_list
    error_ignore_file_list = {},
    -- The minimum error level to jump to.
    -- :h compile-mode.error_threshold
    error_threshold = require("compile-mode").level.WARNING,
    -- Automatically jump to the first error.
    -- :h compile-mode.auto_jump_to_first_error
    auto_jump_to_first_error = false,
    -- How long to highlight an error's location when jumping to it.
    -- :h compile-mode.error_locus_highlight
    error_locus_highlight = 500,
    -- Use Neovim diagnostics instead of opening the compilation buffer.
    -- :h compile-mode.use_diagnostics
    use_diagnostics = false,
    -- Default to calling `:Compile` for `:Recompile`
    -- when there's no previous command.
    -- :h compile-mode.recompile_no_fail
    recompile_no_fail = false,
    -- Ask to save unsaved buffers before compiling.
    -- :h compile-mode.ask_about_save
    ask_about_save = true,
    -- Ask to interrupt already running commands.
    -- :h compile-mode.ask_to_interrupt
    ask_to_interrupt = true,
    -- The name for the compilation buffer.
    -- :h compile-mode.buffer_name
    buffer_name = "*compilation*",
    -- The format for the time information
    -- at the top of the compilation buffer
    -- :h compile-mode.time_format
    time_format = "%a %b %e %H:%M:%S",
    -- Maximum number of lines allowed in the compilation buffer.
    -- :h compile-mode.max_lines
    max_lines = nil,
    -- List of regexes to hide from the output.
    -- :h compile-mode.hidden_output
    hidden_output = {},
    -- A table of environment variables to pass to commands.
    -- :h compile-mode.environment
    environment = nil,
    -- Clear all environment variables for each command.
    -- :h compile-mode.clear_environment
    clear_environment = false,
    -- Fix compilation for plugins like `nvim-cmp`.
    -- :h compile-mode.input_word_completion
    input_word_completion = false,
    -- Hide the compliation buffer.
    -- :h compile-mode.hidden_buffer
    hidden_buffer = false,
    -- Automatically focus the compilation buffer.
    -- :h compile-mode.focus_compilation_buffer
    focus_compilation_buffer = false,
    -- Automatically move the cursor to the end of the compilation buffer.
    -- :h compile-mode.auto_scroll
    auto_scroll = true,
    -- Jump back past the end/beginning of the errors
    -- with `:NextError`/`:PrevError`
    -- :h compile-mode.use_circular_error_navigation
    use_circular_error_navigation = false,
    -- Print debug information.
    -- :h compile-mode.debug
    debug = false,
    -- Use a pseudo terminal for command execution.
    -- :h compile-mode.use_pseudo_terminal
    use_pseudo_terminal = false,
}
vim.keymap.set("n", "<leader>cc", "<CMD>Compile<CR>", { desc = "Emacs like compile command" })

-- -----------------------------------------------------
-- LSP and formatting
-- -----------------------------------------------------
require("mason").setup({})

require("conform").setup({
    format_on_save = nil,
    lsp_format = { "fallback" },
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
    },
})
vim.keymap.set("n", "<leader>bf",
               function ()
                   require("conform").format()
               end,
               { desc = "Format using Conform" })

vim.lsp.enable({
    "autotools_ls",
    "clangd",
    "emmylua_ls",
    -- "lua_ls",
    -- "marksman", -- musl support problems
    "ruff",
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
