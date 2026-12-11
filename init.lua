vim.g.mapleader = ","
vim.g.maplocalleader = ","

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- [[ Setting options ]]
-- See `:help vim.o`
-- NOTE: You can change these options as you wish!
--  For more options, you can see `:help option-list`

vim.opt.fillchars:append { eob = " " }
vim.o.ruler = false
vim.o.syntax = "enabled"
vim.o.mouse = ""
vim.o.termguicolors = true
vim.o.showmode = false
vim.o.breakindent = true
vim.o.undofile = true
vim.o.tabstop = 4
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = "yes"
vim.o.updatetime = 250
vim.o.timeoutlen = 500
vim.o.termguicolors = true
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.list = false
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.opt.foldlevelstart = 7
vim.o.inccommand = ""
vim.o.cursorline = false
vim.o.scrolloff = 0
vim.o.confirm = true
vim.o.hlsearch = false
-- Follow the desktop light/dark preference (single source of truth, shared across the system)
-- Returns "dark", "light", or nil when there is no preference to be read at all.
-- Headless and SSH-only boxes fall in that last case: `gsettings' is installed on
-- plenty of them, but with no session behind it `color-scheme' reports its unset
-- value `default' -- the absence of a preference, not a vote for light. So probe for
-- a session first, the same way the Doom config probes for an auto-dark detection
-- method before trusting it.
local function desktop_preference()
	-- macOS has no gsettings. `AppleInterfaceStyle' exists only in Dark mode; in
	-- Light mode the key is absent and `defaults' exits non-zero. A missing key is a
	-- real answer here (macOS always has a mode), unlike gsettings' `default' above.
	if vim.fn.has("mac") == 1 then
		local ok, out = pcall(vim.fn.system, { "defaults", "read", "-g", "AppleInterfaceStyle" })
		if ok and vim.v.shell_error == 0 and type(out) == "string" and out:find("Dark") then
			return "dark"
		end
		return "light"
	end
	local function has_env(name)
		local v = vim.env[name]
		return v ~= nil and v ~= ""
	end
	if not (has_env("XDG_CURRENT_DESKTOP") or has_env("WAYLAND_DISPLAY") or has_env("DISPLAY")) then
		return nil
	end
	local ok, out = pcall(vim.fn.system, { "gsettings", "get", "org.gnome.desktop.interface", "color-scheme" })
	-- NOTE: `vim.fn.system' does not raise when the binary is missing -- it hands back
	-- the shell's error text and sets v:shell_error -- so the exit code needs checking
	-- too, or "gsettings: command not found" counts as a successful read.
	if not ok or vim.v.shell_error ~= 0 or type(out) ~= "string" then
		return nil
	end
	if out:find("dark") then
		return "dark"
	end
	-- `prefer-light', and `default' -- which is what GNOME's Appearance panel actually
	-- sets for Light, so it has to stay on this side of the split.
	if out:find("light") or out:find("default") then
		return "light"
	end
	return nil
end
local function theme_is_dark()
	-- Unreadable preference falls back to light, matching the Doom config and the
	-- rest of the repo: only an explicit `prefer-dark' turns the dark theme on.
	return desktop_preference() == "dark"
end
local IS_DARK = theme_is_dark()
vim.o.laststatus = 0
vim.o.cmdheight = 0
-- vim.cmd.colorscheme("quiet")

-- Helper function to use minimal telescope theme
local function use_minimal(fn, overrides)
	local minimal_conf = {
		previewer = false,
		theme = "dropdown",
		sorting_strategy = "ascending",
		layout_config = {
			width = 0.7,
			height = 0.5,
			prompt_position = "top",
		},
	}
	overrides = overrides or {}
	return function()
		fn(vim.tbl_extend("force", minimal_conf, overrides))
	end
end
-- [[ Basic Keymaps ]]
-- Open diagnostics quickfix list
vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist)
-- Show the diagnostic message(s) for the line under the cursor in a popup
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float)
-- Toggle diagnostics in the gutter
vim.keymap.set("n", "<leader>td", function()
	vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end)
-- Toggle git signs in the gutter
vim.keymap.set("n", "<leader>tg", ":Gitsigns toggle_signs<CR>", { silent = true })

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		error("Error cloning lazy.nvim:\n" .. out)
	end
end

---@type vim.Option
local rtp = vim.opt.rtp
rtp:prepend(lazypath)

-- [[ Configure and install plugins ]]
--
--  To check the current status of your plugins, run
--    :Lazy
require("lazy").setup({
	"NMAC427/guess-indent.nvim", -- Detect tabstop and shiftwidth automatically
	{ -- Move between nvim splits and tmux panes with the same Ctrl + h/j/k/l keys
		"christoomey/vim-tmux-navigator",
		cmd = {
			"TmuxNavigateLeft",
			"TmuxNavigateDown",
			"TmuxNavigateUp",
			"TmuxNavigateRight",
			"TmuxNavigatePrevious",
		},
		keys = {
			{ "<C-h>", "<cmd>TmuxNavigateLeft<cr>", desc = "Go to the left split/pane" },
			{ "<C-j>", "<cmd>TmuxNavigateDown<cr>", desc = "Go to the down split/pane" },
			{ "<C-k>", "<cmd>TmuxNavigateUp<cr>", desc = "Go to the up split/pane" },
			{ "<C-l>", "<cmd>TmuxNavigateRight<cr>", desc = "Go to the right split/pane" },
			{ "<C-\\>", "<cmd>TmuxNavigatePrevious<cr>", desc = "Go to the previous split/pane" },
		},
	},
	-- Light: Alabaster (tonsky's scheme). Truecolor, and it picks light vs dark
	-- off &background, which apply_theme sets before loading it.
	-- Dark: Black Metal. Both are truecolor, so termguicolors just stays on.
	{ "p00f/alabaster.nvim", lazy = false, priority = 1000 },
	{ "metalelf0/black-metal-theme-neovim", lazy = false, priority = 1000 },
	{
		"nvim-tree/nvim-tree.lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		keys = {
			{ "\\", "<cmd>NvimTreeToggle<cr>", silent = true },
			{ "|", "<cmd>NvimTreeFindFile<cr>", silent = true },
		},
		opts = {
			git = { enable = false },
			renderer = {
				special_files = {},
				icons = { show = { file = false, folder = false, folder_arrow = false } },
			},
			view = { side = "right", width = 40 },
			actions = { open_file = { quit_on_open = true } },
		},
	},

	-- See `:help gitsigns` to understand what the configuration keys do
	{ -- Adds git related signs to the gutter, as well as utilities for managing changes
		"lewis6991/gitsigns.nvim",
		opts = {
			signcolumn = false, -- signs hidden by default; toggle with <leader>tg
			signs = {
				add = { text = "+" },
				change = { text = "~" },
				delete = { text = "_" },
				topdelete = { text = "‾" },
				changedelete = { text = "~" },
			},
			on_attach = function(bufnr)
				local gs = require("gitsigns")
				vim.keymap.set("n", "<leader>hr", gs.reset_hunk)
				vim.keymap.set("n", "]h", function()
					gs.nav_hunk("next")
				end)
				vim.keymap.set("n", "[h", function()
					gs.nav_hunk("prev")
				end)
			end,
		},
	},

	{ -- Fuzzy Finder (files, lsp, etc)
		"nvim-telescope/telescope.nvim",
		event = "VimEnter",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{ -- If encountering errors, see telescope-fzf-native README for installation instructions
				"nvim-telescope/telescope-fzf-native.nvim",
				build = "make",
				cond = function()
					return vim.fn.executable("make") == 1
				end,
			},
			{ "nvim-telescope/telescope-ui-select.nvim" },
			{ "nvim-tree/nvim-web-devicons", enabled = vim.g.have_nerd_font },
		},
		config = function()
			require("telescope").setup({
				defaults = {
					path_display = { "truncate" },
				},
				extensions = {
					fzf = {
						fuzzy = false, -- only do exact matching
					},
					["ui-select"] = {
						require("telescope.themes").get_dropdown(),
					},
				},
				pickers = {
					buffers = {
						sort_mru = true,
						sort_lastused = true,
						-- initial_mode = 'normal',
						mappings = {
							i = { ["<C-d>"] = "delete_buffer" }, -- in insert mode
							n = { ["<C-d>"] = "delete_buffer" }, -- in normal mode
						},
					},
				},
			})

			-- Enable Telescope extensions if they are installed
			pcall(require("telescope").load_extension, "fzf")
			pcall(require("telescope").load_extension, "ui-select")

			-- See `:help telescope.builtin`
			local builtin = require("telescope.builtin")

			vim.keymap.set("n", "<leader>sr", builtin.resume)
			vim.keymap.set("n", "<leader>sf", use_minimal(builtin.find_files))
			vim.keymap.set("n", "<leader>sw", use_minimal(builtin.grep_string))
			vim.keymap.set("n", "<leader>sg", use_minimal(builtin.live_grep))
			vim.keymap.set("n", "<leader>s/", use_minimal(builtin.live_grep, { grep_open_files = true }))
			vim.keymap.set("n", "<leader>/", use_minimal(builtin.current_buffer_fuzzy_find))
			vim.keymap.set("n", "<leader><leader>", use_minimal(builtin.buffers, { show_all_buffers = true }))
			vim.keymap.set("n", "<leader>sp", function()
				use_minimal(builtin.live_grep, { default_text = vim.fn.expand("<cword>") })()
			end)
			-- Symbols in the current buffer, grouped by kind and sorted by name.
			-- Telescope's lsp_document_symbols keeps file order, so fetch and sort by hand.
			local kind_order = {
				Module = 1, Namespace = 1, -- no Package: lua_ls reports every if/for block as one
				Class = 2, Interface = 2, Struct = 2, Enum = 2,
				Constructor = 3, Method = 3, Function = 3,
				-- Variables, constants and struct fields are left out: this picker is for jumping
				-- to definitions, and they only bury the functions.
			}
			local function sorted_document_symbols(opts)
				opts = opts or {}
				local bufnr = vim.api.nvim_get_current_buf()
				local client = vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/documentSymbol" })[1]
				local params = { textDocument = vim.lsp.util.make_text_document_params(bufnr) }
				client:request("textDocument/documentSymbol", params, function(err, result)
					if err or not result then
						vim.notify("No document symbols", vim.log.levels.INFO)
						return
					end
					-- Prune the hierarchy: keep descending through modules, classes and blocks,
					-- but not into function bodies, so locals and parameters are skipped.
					-- clangd also lists a C prototype and its definition as two symbols with the
					-- same name: keep one per name and kind, the one spanning the most lines (the body).
					local function span(sym)
						local r = sym.range or (sym.location and sym.location.range)
						return r and (r["end"].line - r.start.line) or 0
					end
					local function prune(symbols)
						local kept, index = {}, {}
						for _, sym in ipairs(symbols) do
							local kind = vim.lsp.protocol.SymbolKind[sym.kind]
							if kind == "Function" or kind == "Method" or kind == "Constructor" then
								sym.children = nil
							elseif sym.children then
								sym.children = prune(sym.children)
							end
							local key = sym.kind .. "\0" .. sym.name
							local i = index[key]
							if not i then
								table.insert(kept, sym)
								index[key] = #kept
							elseif span(sym) > span(kept[i]) then
								kept[i] = sym
							end
						end
						return kept
					end
					local all = vim.lsp.util.symbols_to_items(prune(result), bufnr, client.offset_encoding)
					local items = vim.tbl_filter(function(item)
						return kind_order[item.kind] ~= nil
					end, all)
					-- Some servers (marksman for markdown headings) report only kinds filtered
					-- out above: show everything rather than an empty picker.
					if #items == 0 then
						items = all
					end
					table.sort(items, function(a, b)
						local ka, kb = kind_order[a.kind] or 9, kind_order[b.kind] or 9
						if ka ~= kb then
							return ka < kb
						end
						-- text is "[Kind] name"; compare the name part
						local na = a.text:match("%] (.*)$") or a.text
						local nb = b.text:match("%] (.*)$") or b.text
						return na:lower() < nb:lower()
					end)
					local pickers = require("telescope.pickers")
					local finders = require("telescope.finders")
					local make_entry = require("telescope.make_entry")
					local conf = require("telescope.config").values
					opts = require("telescope.themes").get_dropdown(opts)
					pickers
						.new(opts, {
							prompt_title = "Document Symbols",
							finder = finders.new_table({
								results = items,
								entry_maker = make_entry.gen_from_lsp_symbols(opts),
							}),
							previewer = opts.previewer ~= false and conf.qflist_previewer(opts) or nil,
							sorter = conf.prefilter_sorter({
								tag = "symbol_type",
								sorter = conf.generic_sorter(opts),
							}),
						})
						:find()
				end, bufnr)
			end
			-- Without LSP, Telescope's treesitter picker needs both a parser and a `locals'
			-- query for the language; it errors otherwise (plain text, markdown, no filetype).
			local function has_ts_locals()
				local ok, parser = pcall(vim.treesitter.get_parser, 0)
				if not ok or not parser then
					return false
				end
				local qok, query = pcall(vim.treesitter.query.get, parser:lang(), "locals")
				return qok and query ~= nil
			end
			-- Last resort: jump between heading-like lines, or fuzzy-find the buffer.
			local outline_patterns = {
				markdown = "^#+%s", -- # Heading
				org = "^%*+%s", -- * Heading
				rst = "^[=%-~^\"'`#*+]+%s*$", -- underline rows; the title is the line above
			}
			local function outline_picker()
				local pattern = outline_patterns[vim.bo.filetype]
				if not pattern then
					return use_minimal(builtin.current_buffer_fuzzy_find)()
				end
				local bufnr = vim.api.nvim_get_current_buf()
				local fname = vim.api.nvim_buf_get_name(bufnr)
				local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
				local items = {}
				for i, line in ipairs(lines) do
					if line:match(pattern) then
						local lnum, text = i, line
						if vim.bo.filetype == "rst" then
							lnum, text = i - 1, lines[i - 1] or ""
						end
						if text:match("%S") then
							table.insert(items, { bufnr = bufnr, filename = fname, lnum = lnum, col = 1, text = text })
						end
					end
				end
				if #items == 0 then
					return use_minimal(builtin.current_buffer_fuzzy_find)()
				end
				local conf = require("telescope.config").values
				local opts = require("telescope.themes").get_dropdown({ previewer = false })
				require("telescope.pickers")
					.new(opts, {
						prompt_title = "Outline",
						finder = require("telescope.finders").new_table({
							results = items,
							entry_maker = require("telescope.make_entry").gen_from_quickfix(opts),
						}),
						sorter = conf.generic_sorter(opts),
					})
					:find()
			end
			local function document_symbols()
				local has_lsp = #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/documentSymbol" }) > 0
				if has_lsp then
					use_minimal(sorted_document_symbols, { symbol_width = 40, path_display = "hidden" })()
				elseif has_ts_locals() then
					use_minimal(builtin.treesitter, { symbols = { "function", "method" } })()
				else
					outline_picker()
				end
			end
			vim.keymap.set("n", "<leader>ss", document_symbols)
			vim.keymap.set("n", "gO", document_symbols)
		end,
	},
	{
		"folke/lazydev.nvim",
		ft = "lua",
		dependencies = {
			{ "Bilal2453/luvit-meta", lazy = true }, -- Add this line
		},
		opts = {
			library = {
				{ path = "luvit-meta/library", words = { "vim%.uv" } },
			},
		},
	},
	{
		"folke/todo-comments.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = {
			signs = true,
		},
	},
	{
		"kylechui/nvim-surround",
		event = "VeryLazy",
		opts = {},
	},
	{
		-- Main LSP Configuration
		"neovim/nvim-lspconfig",
		dependencies = {
			{ "mason-org/mason.nvim", opts = {} },
			"mason-org/mason-lspconfig.nvim",
			"WhoIsSethDaniel/mason-tool-installer.nvim",
			{
				"j-hui/fidget.nvim",
				opts = {
					notification = {
						window = {
							normal_hl = "Normal",
							winblend = 0,
							border = "none",
						},
					},
				},
			},
			"saghen/blink.cmp",
		},
		config = function()
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
				callback = function(event)
					local map = function(keys, func, _, mode)
						mode = mode or "n"
						vim.keymap.set(mode, keys, func, { buffer = event.buf })
					end

					-- Rename symbol
					map("grn", vim.lsp.buf.rename)

					-- Find references
					map("grr", require("telescope.builtin").lsp_references)

					-- Go to implementation
					map("gri", require("telescope.builtin").lsp_implementations)

					-- Go to definition
					map("grd", require("telescope.builtin").lsp_definitions)

					-- Go to declaration
					map("grD", vim.lsp.buf.declaration)

					-- Open workspace symbols
					map("gW", require("telescope.builtin").lsp_dynamic_workspace_symbols)

					-- Go to type definition
					map("grt", require("telescope.builtin").lsp_type_definitions)
				end,
			})

			-- Diagnostic Config
			-- See :help vim.diagnostic.Opts
			vim.diagnostic.config({
				severity_sort = true,
				update_in_insert = false,
				float = { border = "rounded", source = "if_many" }, -- popup shown by <leader>e / vim.diagnostic.open_float
				underline = false, -- { severity = vim.diagnostic.severity.ERROR },
				signs = vim.g.have_nerd_font and {
					text = {
						[vim.diagnostic.severity.ERROR] = "󰅚 ",
						[vim.diagnostic.severity.WARN] = "󰀪 ",
						[vim.diagnostic.severity.INFO] = "󰋽 ",
						[vim.diagnostic.severity.HINT] = "󰌶 ",
					},
				} or {},
				virtual_text = false,
			})

			-- Diagnostics are off by default; toggle with <leader>td
			vim.diagnostic.enable(false)

			local capabilities = require("blink.cmp").get_lsp_capabilities()

			local servers = {
				clangd = {
					cmd = { "clangd", "--background-index" },
					filetypes = { "c", "cpp", "objc", "objcpp", "cuda", "proto", "arduino" },
					-- compile_flags.txt / compile_commands.json are default root markers,
					-- so the project root (and its flags) are picked up automatically.
				},
				emmet_language_server = {
					filetypes = {
						"html",
						"typescriptreact",
						"javascriptreact",
						"css",
						"sass",
						"scss",
						"less",
						"svelte",
						"vue",
					},
				},
				pyright = {},
				ts_ls = {},
				lua_ls = {
					-- cmd = { ... },
					-- filetypes = { ... },
					-- capabilities = {},
					settings = {
						Lua = {
							completion = {
								callSnippet = "Replace",
							},
							-- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
							-- diagnostics = { disable = { 'missing-fields' } },
						},
					},
				},
			}

			local ensure_installed = vim.tbl_keys(servers or {})
			vim.list_extend(ensure_installed, { "stylua" })
			require("mason-tool-installer").setup({ ensure_installed = ensure_installed })

			-- Neovim 0.11+ / mason-lspconfig v2 dropped the `handlers` mechanism.
			-- Register each server's config with `vim.lsp.config`, then let
			-- mason-lspconfig auto-enable the installed ones. (The old handlers
			-- block was silently ignored, so clangd never picked up the
			-- `arduino` filetype -- which is why .ino files got no LSP at all.)
			vim.lsp.config("*", { capabilities = capabilities })
			for server_name, server_config in pairs(servers) do
				vim.lsp.config(server_name, server_config)
			end

			require("mason-lspconfig").setup({
				ensure_installed = {}, -- installs handled by mason-tool-installer above
				automatic_enable = true,
			})
		end,
	},

	{ -- Autoformat (<leader>f to format buffer)
		"stevearc/conform.nvim",
		event = { "BufWritePre" },
		cmd = { "ConformInfo" },
		keys = {
			{
				"<leader>f",
				function()
					require("conform").format({ async = true, lsp_format = "fallback" })
				end,
				mode = "",
			},
		},
		opts = {
			notify_on_error = false,
			format_on_save = false,
			formatters_by_ft = {
				lua = { "stylua" },
				c = { "clang-format" },
				cpp = { "clang-format" },
				arduino = { "clang-format" },
				python = function(bufnr)
					if require("conform").get_formatter_info("ruff_format", bufnr).available then
						return { "ruff_format" }
					else
						return { "isort", "black" }
					end
				end,
				javascript = { "prettierd" },
				typescript = { "prettierd" },
				javascriptreact = { "prettierd" },
				typescriptreact = { "prettierd" },
				json = { "prettierd" },
				html = { "prettierd" },
				css = { "prettierd" },
				scss = { "prettierd" },
				less = { "prettierd" },
				yaml = { "prettierd" },
				markdown = { "prettierd" },
				graphql = { "prettierd" },
				go = { "gofmt", "goimports" },
			},
		},
	},

	{ -- Autocompletion
		"saghen/blink.cmp",
		event = "VimEnter",
		version = "1.*",
		dependencies = {
			"folke/lazydev.nvim",
		},
		--- @module 'blink.cmp'
		--- @type blink.cmp.Config
		opts = {
			keymap = {
				preset = "super-tab",
				-- preset = 'default',
				["<C-e>"] = { "show", "show_documentation", "hide_documentation" },
			},

			appearance = {
				nerd_font_variant = "mono",
			},

			completion = {
				-- Only show the completion menu when triggered by hand (<C-e>), without a scrollbar
				menu = { auto_show = false, scrollbar = false },

				-- Documentation settings
				documentation = { auto_show = false },

				-- Don't pop up while typing keywords or trigger characters (e.g. ".")
				trigger = {
					show_on_keyword = false,
					show_on_trigger_character = false,
				},

				list = {
					selection = {
						preselect = true,
						auto_insert = true,
					},
				},
			},

			sources = {
				default = function()
					return { "lsp", "path", "snippets", "lazydev" }
				end,
				providers = {
					lazydev = { module = "lazydev.integrations.blink", score_offset = 100 },
					-- Hide LSP-provided snippets; keep our own from ~/.config/nvim/snippets
					lsp = {
						transform_items = function(_, items)
							return vim.tbl_filter(function(item)
								return item.kind ~= require("blink.cmp.types").CompletionItemKind.Snippet
							end, items)
						end,
					},
				},
			},

			snippets = { preset = "default" },

			-- Blink.cmp includes an optional, recommended rust fuzzy matcher,
			-- which automatically downloads a prebuilt binary when enabled.
			--
			-- By default, we use the Lua implementation instead, but you may enable
			-- the rust implementation via `'prefer_rust_with_warning'`
			--
			-- See :h blink-cmp-config-fuzzy for more information
			fuzzy = { implementation = "prefer_rust" },

			-- Shows a signature help window while you type arguments for a function
			signature = { enabled = false },
		},
	},
	{ -- Highlight, edit, and navigate code
		"nvim-treesitter/nvim-treesitter",
		branch = "main", -- this config uses the main-branch API (install/get_available)
		dependencies = {
			{ "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },
		},
		build = ":TSUpdate",
		config = function()
			local ts = require("nvim-treesitter")
			ts.setup()

			-- Use cpp parser for arduino (.ino) files
			vim.treesitter.language.register("cpp", "arduino")

			-- Find the name of parsers with:
			--  := require("nvim-treesitter").get_available()
			-- (LaTeX clashes with Vimtex)
			local languages = {
				"bash",
				"c",
				"cpp",
				"css",
				"diff",
				"fish",
				"go",
				"html",
				"java",
				"javascript",
				"json",
				"lua",
				"luadoc",
				"markdown",
				"markdown_inline",
				"python",
				"query",
				"sql",
				"tsx",
				"typescript",
				"vim",
				"vimdoc",
				"yaml",
				"zig",
			}

			-- Install missing parsers in the background (already-installed ones are skipped)
			ts.install(languages)

			local filetypes = {}
			for _, lang in ipairs(languages) do
				for _, ft in ipairs(vim.treesitter.language.get_filetypes(lang)) do
					table.insert(filetypes, ft)
				end
			end

			vim.api.nvim_create_autocmd("FileType", {
				pattern = filetypes,
				callback = function()
					-- pcall: the parser may not be installed yet on a fresh setup
					if pcall(vim.treesitter.start) then
						vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
						vim.wo[0][0].foldmethod = "expr"
					end
					-- Indentation is Experimental
					-- vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end,
			})

			-- Textobjects: on the main branch keymaps are set by hand, not via setup opts
			require("nvim-treesitter-textobjects").setup({
				select = { lookahead = true },
				move = { set_jumps = true },
			})
			local function select_obj(query)
				return function()
					require("nvim-treesitter-textobjects.select").select_textobject(query, "textobjects")
				end
			end
			vim.keymap.set({ "x", "o" }, "af", select_obj("@function.outer"))
			vim.keymap.set({ "x", "o" }, "if", select_obj("@function.inner"))
			vim.keymap.set({ "x", "o" }, "ac", select_obj("@class.outer"))
			vim.keymap.set({ "x", "o" }, "ic", select_obj("@class.inner"))
			vim.keymap.set({ "x", "o" }, "aC", select_obj("@comment.outer"))
			vim.keymap.set({ "x", "o" }, "iC", select_obj("@comment.inner"))
			local function move_to(dir, query)
				return function()
					require("nvim-treesitter-textobjects.move")["goto_" .. dir](query, "textobjects")
				end
			end
			vim.keymap.set({ "n", "x", "o" }, "]f", move_to("next_start", "@function.outer"))
			vim.keymap.set({ "n", "x", "o" }, "[f", move_to("previous_start", "@function.outer"))
			vim.keymap.set({ "n", "x", "o" }, "]c", move_to("next_start", "@class.outer"))
			vim.keymap.set({ "n", "x", "o" }, "[c", move_to("previous_start", "@class.outer"))
		end,
	},
})

-- todo-comments keywords. Real hex now that both colorschemes are truecolor;
-- these were cterm indices while the light theme was cterm-only.
local todo_colors = {
	FIX = "#aa3731",
	TODO = "#325cc0",
	HACK = "#cb9000",
	WARN = "#cb9000",
	PERF = "#7a3e9d",
	NOTE = "#448c27",
	TEST = "#7a3e9d",
}
for kw, color in pairs(todo_colors) do
	vim.api.nvim_set_hl(0, "TodoBg" .. kw, { bg = color, fg = "#f7f7f7", bold = true })
	vim.api.nvim_set_hl(0, "TodoFg" .. kw, { fg = color })
	vim.api.nvim_set_hl(0, "TodoSign" .. kw, { fg = color })
end

-- Smart indentation rules by filetype
vim.api.nvim_create_autocmd("FileType", {
	pattern = {
		"javascript",
		"typescript",
		"javascriptreact",
		"typescriptreact",
		"css",
		"scss",
		"html",
		"json",
		"yaml",
		"lua",
	},
	callback = function()
		vim.bo.expandtab = true -- use spaces instead of tabs
		vim.bo.tabstop = 2 -- show tabs as 2 spaces
		vim.bo.shiftwidth = 2 -- indentation size
		vim.bo.softtabstop = 2
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "python", "htmldjango" },
	callback = function()
		vim.bo.expandtab = true
		vim.bo.tabstop = 4
		vim.bo.shiftwidth = 4
		vim.bo.softtabstop = 4
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "c", "cpp", "arduino" },
	callback = function()
		vim.bo.expandtab = false
		vim.bo.tabstop = 4
		vim.bo.shiftwidth = 4
		vim.bo.softtabstop = 0
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "go" },
	callback = function()
		vim.bo.expandtab = false
		vim.bo.tabstop = 4
		vim.bo.shiftwidth = 4
		vim.bo.softtabstop = 0
	end,
})

-- [[ Light/dark theming ]]
-- Transparent background (so the terminal's colors show through) plus a couple of
-- per-mode highlight tweaks, re-asserted after every colorscheme load — including
-- a manual :colorscheme — so they can't be wiped by one that bypasses apply_theme.
local function apply_overrides()
	for _, group in ipairs({ "Normal", "NormalFloat", "SignColumn", "LineNr", "EndOfBuffer" }) do
		vim.api.nvim_set_hl(0, group, { bg = "none" })
	end
	-- Telescope selection: no background and no fg, so devicon colours and
	-- match highlights survive on the selected row. Bold text plus a coloured
	-- caret mark it instead. Applies to every picker.
	vim.api.nvim_set_hl(0, "TelescopeSelection", { bold = true })
	if vim.o.background == "dark" then
		vim.api.nvim_set_hl(0, "TelescopeSelectionCaret", { fg = "#c1c1c1", bold = true })
	else
		vim.api.nvim_set_hl(0, "TelescopeSelectionCaret", { fg = "#1d4ed8", bold = true })
	end
	-- Black metal marks read-only variables with an annoying white background; clear it
	vim.api.nvim_set_hl(0, "@lsp.mod.readonly", {})
	-- No italics, regardless of colorscheme. Alabaster uses none by design; this
	-- is here for black-metal and for any plugin that sets its own.
	--
	-- Both attribute sets, still. Not because either colorscheme is cterm-only
	-- any more -- both are truecolor now -- but because nvim's OWN defaults ship
	-- `Italic` and `@markup.italic` with cterm italic set and gui italic unset.
	-- With termguicolors on those never render, so this is belt-and-braces for
	-- the case where nvim runs somewhere truecolor is unavailable (TERM=linux,
	-- a dumb ssh target) and falls back to cterm attributes.
	for group, hl in pairs(vim.api.nvim_get_hl(0, {})) do
		if hl.italic or (hl.cterm and hl.cterm.italic) then
			hl.italic = nil
			if hl.cterm then
				hl.cterm.italic = nil
			end
			vim.api.nvim_set_hl(0, group, hl)
		end
	end
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("theme-overrides", { clear = true }),
	callback = apply_overrides,
})

-- Apply the colorscheme for the given mode
local function apply_theme(dark)
	vim.o.background = dark and "dark" or "light"
	if dark then
		require("black-metal").setup({
			variant = "dark",
			theme = "marduk",
			favor_treesitter_hl = true,
			transparent = true,
			code_style = {
				comments = "none",
				conditionals = "none",
				functions = "none",
				keywords = "none",
				headings = "bold", -- Markdown headings
				operators = "none",
				keyword_return = "none",
				strings = "none",
				variables = "none",
			},
		})
		require("black-metal").load()
	else
		-- alabaster.nvim reads &background, set just above, to pick light vs dark.
		vim.cmd.colorscheme("alabaster")
	end
	-- black-metal's load() applies highlights without going through :colorscheme,
	-- so the ColorScheme autocmd may not fire — re-assert directly (idempotent)
	apply_overrides()
end

apply_theme(IS_DARK)

-- Re-sync to the current desktop light/dark preference without restarting Neovim
vim.api.nvim_create_user_command("ThemeSync", function()
	apply_theme(theme_is_dark())
end, {})
vim.keymap.set("n", "<leader>ut", function()
	apply_theme(theme_is_dark())
end, { desc = "Sync colorscheme to desktop light/dark" })

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
