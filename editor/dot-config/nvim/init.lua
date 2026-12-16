-- vim: foldmethod=marker foldlevel=0

-- Options {{{
---@diagnostic disable: undefined-global
vim.g.mapleader = " "
vim.opt.clipboard = "unnamedplus" -- use system clipboard
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.have_nerd_font = true
vim.opt.nu = true
vim.opt.relativenumber = true
vim.opt.smartindent = true
vim.opt.wrap = false
vim.opt.linebreak = true
vim.opt.swapfile = false
vim.opt.termguicolors = true
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 250
vim.opt.inccommand = "split"
vim.opt.winborder = "rounded"
vim.opt.cursorline = true
vim.opt.scrolloff = 10
vim.opt.showmode = false
vim.opt.laststatus = 3
vim.opt.showtabline = 2
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.opt.foldmethod = "indent"
vim.opt.foldtext = ""
vim.opt.foldnestmax = 4
vim.opt.foldlevel = 99
vim.opt.shell = "zsh"
vim.loader.enable() -- Lua bytecode cache for faster startup
-- }}}

-- Vim Pack {{{
vim.pack.add({
	"https://github.com/nvim-lua/plenary.nvim",

	-- Completion
	"https://github.com/hrsh7th/nvim-cmp",
	"https://github.com/hrsh7th/cmp-nvim-lsp",
	"https://github.com/hrsh7th/cmp-buffer",
	"https://github.com/hrsh7th/cmp-path",
	"https://github.com/hrsh7th/cmp-cmdline",
	"https://github.com/milanglacier/minuet-ai.nvim",

	-- Snippets
	"https://github.com/L3MON4D3/LuaSnip",
	"https://github.com/saadparwaiz1/cmp_luasnip",

	-- Treesitter
	"https://github.com/nvim-treesitter/nvim-treesitter",
	"https://github.com/nvim-treesitter/nvim-treesitter-context",
	"https://github.com/mason-org/mason.nvim",

	-- Markdown
	"https://github.com/MeanderingProgrammer/render-markdown.nvim",
	"https://github.com/iamcco/markdown-preview.nvim",

	-- Icons
	"https://github.com/nvim-tree/nvim-web-devicons",

	-- Git
	"https://github.com/lewis6991/gitsigns.nvim",

	-- Editor behavior
	"https://github.com/tpope/vim-sleuth",

	-- Theme
	"https://github.com/folke/tokyonight.nvim",

	-- Statusline
	"https://github.com/nvim-lualine/lualine.nvim",

	-- Harpoon 2
	{
		src = "https://github.com/ThePrimeagen/harpoon",
		version = "harpoon2",
	},

	-- File explorer
	"https://github.com/nvim-mini/mini.files",

	-- Utilities
	"https://github.com/folke/snacks.nvim",

	-- Formatting
	"https://github.com/stevearc/conform.nvim",
})
-- }}}

-- Helper functions {{{
local home = vim.uv.os_homedir()
local cached_key

local function get_api_key()
	if cached_key then
		return cached_key
	end
	local key = vim.fn.system({ "gpg", "--quiet", "--batch", "--decrypt", home .. "/.secrets/laroute-credentials" })
	if vim.v.shell_error ~= 0 then
		error("Could not read the API key")
	end

	cached_key = vim.trim(key)
	if cached_key == "" then
		error("The API key is empty")
	end

	return cached_key
end
-- }}}

-- Theme {{{
require("tokyonight")
vim.cmd([[colorscheme tokyonight-night]])
require("lualine").setup()
-- }}}

-- Harpoon 2 {{{
local harpoon = require("harpoon")

harpoon:setup()

-- Mouse click handler
function _G.harpoon_tabline_click(minwid, clicks, button, modifiers)
	if button == "l" then
		harpoon:list():select(minwid)
	end
end

local function is_current_harpoon_item(item)
	local current_file = vim.api.nvim_buf_get_name(0)

	if current_file == "" then
		return false
	end

	return vim.fn.fnamemodify(current_file, ":p") == vim.fn.fnamemodify(item.value, ":p")
end

-- Build tabline
function _G.harpoon_tabline()
	local items = harpoon:list().items
	local result = {}

	for i, item in ipairs(items) do
		local filename = vim.fn.fnamemodify(item.value, ":t")

		if is_current_harpoon_item(item) then
			-- Use your colorscheme's existing selected-tab color
			table.insert(result, "%#TabLineSel#")
		else
			-- Use your colorscheme's normal tab color
			table.insert(result, "%#TabLine#")
		end

		-- Make it clickable
		table.insert(result, "%" .. i .. "@v:lua.harpoon_tabline_click@")

		table.insert(result, " " .. i .. ":" .. filename .. " ")

		-- End clickable region
		table.insert(result, "%T")
	end

	table.insert(result, "%#TabLineFill#")

	return table.concat(result)
end

vim.o.tabline = "%!v:lua.harpoon_tabline()"

-- Add file
vim.keymap.set({ "n", "t" }, "<C-w>a", function()
	harpoon:list():add()
	vim.cmd("redrawtabline")
end, {
	desc = "Harpoon: add file",
})

-- Harpoon menu
vim.keymap.set("n", "<C-w>m", function()
	harpoon.ui:toggle_quick_menu(harpoon:list())
end, {
	desc = "Harpoon: menu",
})

-- Jump to Harpoon entries
for i = 1, 4 do
	vim.keymap.set({ "n", "t" }, "<M-" .. i .. ">", function()
		harpoon:list():select(i)
	end, {
		desc = "Harpoon: select " .. i,
	})
end

-- Redraw when changing buffers
vim.api.nvim_create_autocmd({
	"BufEnter",
	"BufWinEnter",
	"BufLeave",
}, {
	callback = function()
		vim.cmd("redrawtabline")
	end,
})
-- }}}

-- Quality of Life {{{
vim.cmd([[
  ca Q q
  ca Qa qa
  ca W w
  ca Wa wa
  ca Wq wq
  nnoremap q: <nop>
]])
vim.keymap.set({ "n", "v" }, "d", '"dd', { noremap = true, silent = true })
vim.keymap.set({ "n", "v" }, "c", '"cc', { noremap = true, silent = true })
vim.keymap.set("n", "D", '"dD', { noremap = true, silent = true })
vim.keymap.set("n", "C", '"cC', { noremap = true, silent = true })
vim.keymap.set("v", "J", ":m '>+1<cr>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<cr>gv=gv")
vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")
vim.keymap.set("v", "<", "<gv", { silent = true, desc = "Dedent and stay in visual mode" })
vim.keymap.set("v", ">", ">gv", { silent = true, desc = "Indent and stay in visual mode" })
vim.keymap.set("n", "s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "[s]earch and replace" })

vim.keymap.set("n", "gy", function()
	vim.fn.setreg("a", "")
	vim.cmd([[silent! %s//\=setreg('a', submatch(0) . "\n", 'a')/gn]])
	vim.fn.setreg("+", vim.fn.getreg("a"))
end, { desc = "Yank search matches to clipboard" })

vim.keymap.set("n", "<leader>=", function()
	local buf = vim.api.nvim_get_current_buf()
	local view = vim.fn.winsaveview()

	local steps = {
		[[keepjumps sil! %s/\r//ge]],
		[[keepjumps sil! %s/[{}]/\r\0\r/ge]],
		[[keepjumps sil! %s/;/\0\r/ge]],
		[[keepjumps sil! %s/\s\+$//e]],
		[[keepjumps sil! %s/\n\{3,}/\r\r/e]],
	}
	vim.api.nvim_buf_call(buf, function()
		for _, step in ipairs(steps) do
			vim.api.nvim_exec2(step, { output = false })
		end
		vim.cmd("normal! gg=G")
	end)

	vim.fn.winrestview(view)
	vim.notify("Formatted", vim.log.levels.INFO)
end, { desc = "Format any file without LSP" })
-- Create parent directories for the current file
vim.api.nvim_create_user_command("Mkdir", function()
  local dir = vim.fn.expand("%:p:h")
  if dir ~= "" then
    vim.fn.mkdir(dir, "p")
  end
end, { desc = "Create parent directories for current file" })
-- }}}

-- Auto commands {{{
vim.api.nvim_create_autocmd("TextYankPost", {
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.hl.hl_op()
	end,
	desc = "Highlight when copying text",
})
-- Markdown settings
vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.breakindent = true
		vim.opt_local.showbreak = "↳ "
		vim.opt_local.smoothscroll = true
		vim.opt_local.signcolumn = "no"
		vim.opt_local.foldcolumn = "0"
		vim.opt_local.cursorline = false
		vim.opt_local.relativenumber = false

		local opts = { buffer = true, silent = true }
		vim.keymap.set({ "n", "v" }, "j", "gj", opts)
		vim.keymap.set({ "n", "v" }, "k", "gk", opts)
		vim.keymap.set({ "n", "v" }, "H", "g^", opts)
		vim.keymap.set({ "n", "v" }, "L", "g$", opts)
	end,
})
-- }}}

-- Git signs {{{
require("gitsigns").setup({
	current_line_blame = true,
	signs = {
		add = { text = "+" },
		change = { text = "~" },
		delete = { text = "_" },
		topdelete = { text = "‾" },
		changedelete = { text = "~" },
	},
	on_attach = function(bufnr)
		local gitsigns = require("gitsigns")
		local function map(mode, l, r, opts)
			opts = opts or {}
			opts.buffer = bufnr
			vim.keymap.set(mode, l, r, opts)
		end
		-- Navigation
		map({ "v", "n" }, "]c", function()
			if vim.wo.diff then
				vim.cmd.normal({ "]c", bang = true })
			else
				gitsigns.nav_hunk("next")
			end
		end)

		map({ "v", "n" }, "[c", function()
			if vim.wo.diff then
				vim.cmd.normal({ "[c", bang = true })
			else
				gitsigns.nav_hunk("prev")
			end
		end)

		-- Actions
		map("n", "<leader>gc", gitsigns.preview_hunk_inline)
		map("n", "<leader>gr", gitsigns.reset_hunk)

		-- Text object
		map({ "o", "x" }, "ih", gitsigns.select_hunk)
		map({ "o", "x" }, "ah", gitsigns.select_hunk)
	end,
})
-- }}}

-- File explorer {{{
require("mini.files").setup({
	mappings = {
		close = "<esc>",
		synchronize = "s",
		go_in_plus = "<CR>",
	},
	windows = {
		preview = true,
		width_preview = 50,
	},
})
vim.keymap.set("n", "<leader>e", function()
	require("mini.files").open(vim.api.nvim_buf_get_name(0), true)
end)
vim.keymap.set("n", "<leader>o", ":Open .<CR>")
-- }}}

-- Snacks {{{
-- Make picker preview wider
local layouts = require("snacks.picker.config.layouts")
layouts["wider_preview"] = vim.tbl_deep_extend("force", layouts["default"], {
	layout = {
		box = "horizontal",
		width = 0.9,
		height = 0.8,
		{ win = "list", width = 0.3 },
		{ win = "preview", width = 0.7 },
	},
})
require("snacks").setup({
	input = { enabled = true },
	bigfile = { enabled = true },
	quickfile = { enabled = true },
	picker = {
		enabled = true,
		layout = { preset = "wider_preview" },
		sources = {
			explorer = {
				layout = {
					preset = "sidebar",
					layout = {
						position = "left",
						width = 25,
					},
				},
			},
		},
	},
	notifier = { enabled = true },
	scope = { enabled = true },
	words = { enabled = true },
	indent = { enabled = true },
	scroll = { enabled = true },
	zen = {
		win = { backdrop = { transparent = false, blend = 0 } },
		toggles = { dim = false },
		show = { statusline = true },
	},
	styles = { snacks_image = { relative = "editor", col = -1 } },
	image = { enabled = true, doc = { inline = false } },
})
-- Pickers
vim.keymap.set("n", "<leader>/", function()
	Snacks.picker.grep()
end)
-- File fuzzy find
vim.keymap.set("n", "<leader><leader>", function()
	Snacks.picker.git_files()
end)
vim.keymap.set("n", "<leader>b", function()
	Snacks.picker.buffers()
end)
vim.keymap.set("n", "<leader>t", function()
	Snacks.explorer()
end)
-- All pickers
vim.keymap.set("n", "<C-p>", function()
	Snacks.picker.pickers()
end)
-- Undo history
vim.keymap.set("n", "<leader>u", function()
	Snacks.picker.undo()
end)
-- Git
vim.keymap.set("n", "<leader>gd", function()
	Snacks.picker.git_diff()
end)
-- Open current file in GitHub
vim.keymap.set("n", "<leader>gh", function()
	Snacks.gitbrowse()
end)
-- Open temp buffer
vim.keymap.set("n", "<C-w>t", function()
	Snacks.scratch.open()
end)
-- Zen
Snacks.toggle
	.new({
		id = "zen",
		name = "Zen",
		get = function()
			return Snacks.zen.win and Snacks.zen.win:valid()
		end,
		set = function()
			Snacks.zen({
				toggles = { dim = true, git_signs = true, diagnostics = true },
			})
		end,
	})
	:map("<leader>z", { desc = "Zen (All)" })
-- Diagnostics toggle
Snacks.toggle.diagnostics():map("<leader>h")
-- }}}

-- LSP setup {{{
vim.lsp.config("*", {
	root_markers = { ".git" },
})

local caps = require("cmp_nvim_lsp").default_capabilities()


vim.lsp.config["bashls"] = {
	cmd = { "bash-language-server", "start" },
	filetypes = { "sh", "bash", "zsh" },
	root_markers = { ".git" },
	capabilities = caps,
}

vim.lsp.config["nil_ls"] = {
	cmd = { "nil" },
	filetypes = { "nix" },
	root_markers = { "flake.nix", "shell.nix", ".git" },
	capabilities = caps,
}

vim.lsp.config["pyright"] = {
	cmd = { "pyright-langserver", "--stdio" },
	filetypes = { "python" },
	root_markers = { "pyproject.toml", "setup.py", ".git" },
	capabilities = caps,
}

vim.lsp.config["gopls"] = {
	cmd = { "gopls" },
	filetypes = { "go", "gomod", "gowork", "gotmpl" },
	root_markers = { "go.mod", "go.work", ".git" },
	capabilities = caps,
}

vim.lsp.config["templ"] = {
    cmd = { "templ", "lsp" },
    filetypes = { "templ" },
    root_markers = { "go.mod", ".git" },
    capabilities = caps,
}

vim.lsp.config["html"] = {
	cmd = { "vscode-html-language-server", "--stdio" },
	filetypes = { "html", "templ" },
	root_markers = { "package.json", ".git" },
	capabilities = caps,
}

vim.lsp.config["jsonls"] = {
	cmd = { "vscode-json-language-server", "--stdio" },
	filetypes = { "json", "jsonc" },
	root_markers = { "package.json", ".git" },
	capabilities = caps,
}

vim.lsp.config["ts_ls"] = {
	cmd = { "typescript-language-server", "--stdio" },
	filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
	root_markers = { "package.json", "tsconfig.json", "jsconfig.json", ".git" },
	capabilities = caps,
}

vim.lsp.config["dockerls"] = {
	cmd = { "docker-langserver", "--stdio" },
	filetypes = { "dockerfile" },
	root_markers = { "Dockerfile", ".git" },
	capabilities = caps,
}

vim.lsp.config["docker_compose_language_service"] = {
	cmd = { "docker-compose-langserver", "--stdio" },
	filetypes = { "yaml" },
	root_markers = {
		"compose.yaml",
		"compose.yml",
		"docker-compose.yaml",
		"docker-compose.yml",
		".git",
	},
	capabilities = caps,
}

for name, _ in pairs(vim.lsp.config._configs) do
	if name ~= "*" then
		vim.lsp.enable(name)
	end
end

vim.keymap.set("n", "gd", vim.lsp.buf.definition)
vim.keymap.set("n", "gD", vim.lsp.buf.declaration)
vim.keymap.set("n", "gr", vim.lsp.buf.references)
vim.keymap.set("n", "gi", vim.lsp.buf.implementation)
-- }}}

-- Completion {{{
local cmp = require("cmp")
local luasnip = require("luasnip")

cmp.setup({
	snippet = {
		expand = function(args)
			luasnip.lsp_expand(args.body)
		end,
	},
	mapping = cmp.mapping.preset.insert({
		["<c-tab>"] = cmp.mapping.complete(),
		["<tab>"] = cmp.mapping.confirm({ select = true }),
		["<c-n>"] = cmp.mapping.select_next_item(),
		["<c-p>"] = cmp.mapping.select_prev_item(),
	}),
	sources = cmp.config.sources({
		{ name = "nvim_lsp" },
		{ name = "luasnip" },
	}, {
		{ name = "buffer" },
	}),
})

require("minuet").setup({
	n_completions = 1,
	request_timeout = 30,
	provider = "openai_compatible",
	provider_options = {
		openai_compatible = {
			name = "LaRoute",
			api_key = get_api_key,
			end_point = "https://laroute.kalvad.cloud/api/v1/chat/completions",
			model = "deepseek/deepseek-v4.1-flash-1214",
			stream = false,
			optional = {
				max_tokens = 256,
				reasoning = { effort = "none" },
			},
		},
	},
	virtualtext = {
		enable = true,
		show_on_completion_menu = true,
		auto_trigger_ft = { "*" },
		keymap = {
			accept = "<C-a>",
			accept_line = "<C-e>",
			prev = "<A-[>",
			next = "<A-]>",
			dismiss = "<A-e>",
		},
	},
})

-- Disable when errors
local original_notify = vim.notify
local minuet_disabled = false

vim.notify = function(msg, level, opts)
    local message = type(msg) == "string" and msg or vim.inspect(msg)

    if not minuet_disabled and message:lower():match("error") then
        minuet_disabled = true

        vim.schedule(function()
            pcall(vim.cmd, "Minuet virtualtext disable")

            original_notify(
                "Minuet disabled until Neovim restarts",
                vim.log.levels.WARN
            )
        end)
    end

    original_notify(msg, level, opts)
end

vim.keymap.set("n", "<leader>ai", "<cmd>Minuet virtualtext toggle<CR>", {
	desc = "Toggle AI inline suggestions",
})
-- }}}

-- Tree-sitter setup {{{
require("treesitter-context").setup()
require("nvim-treesitter.install").compilers = { "zig", "gcc" }
require("nvim-treesitter").setup({
	auto_install = true,
	highlight = {
		enable = true,
	},
	indent = { enable = true },
})
local group = vim.api.nvim_create_augroup("ThePrimeagenTreesitter", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
	group = group,
	callback = function()
		if vim.bo.buftype ~= "" then
			return
		end
		if vim.fn.getfsize(vim.fn.bufname()) > 1000000 then
			return
		end
		local success = pcall(vim.treesitter.start, 0)
		if success then
			vim.opt_local.foldmethod = "expr"
			vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
		end
	end,
})
-- Syntax highlight for todo.txt files
vim.filetype.add({
	pattern = {
		["todo.txt"] = "todotxt",
		[".*%.j2"] = "jinja",
	},
})
require("mason").setup()
-- }}}

-- Conform {{{
require("conform").setup({
	notify_on_error = false,
	formatters_by_ft = {
		lua = { "stylua" },
		python = { "black" },
		go = { "gopls" },
		dockerfile = { "dockerfmt" },
		yaml = { "prettierd", "prettier", stop_after_first = true },
		javascript = { "prettierd", "prettier", stop_after_first = true },
	},
})
vim.keymap.set("n", "<leader>l", function()
	require("conform").format({ async = true, lsp_format = "fallback" })
end)
-- }}}
