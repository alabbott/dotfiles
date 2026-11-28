-- lsp: mason installs servers/tools, nvim-lspconfig supplies server defaults,
-- neovim's built-in client (vim.lsp.enable) + built-in completion do the rest

-- lspconfig name -> mason package
local servers = {
	lua_ls = "lua-language-server",
	bashls = "bash-language-server",
	basedpyright = "basedpyright",
	ruff = "ruff",
	clangd = "clangd",
	html = "html-lsp",
	cssls = "css-lsp",
	jsonls = "json-lsp",
	ts_ls = "typescript-language-server",
}

-- non-lsp tools (linters used by nvim-lint, shellcheck is picked up by bashls)
local tools = { "shellcheck", "htmlhint", "stylelint" }

require("mason").setup() -- also puts mason's bin dir on nvim's PATH

-- install anything missing in the background (see :Mason for progress)
local registry = require("mason-registry")
registry.refresh(function()
	local wanted = vim.list_extend(vim.tbl_values(servers), tools)
	for _, name in ipairs(wanted) do
		local ok, pkg = pcall(registry.get_package, name)
		if ok and not pkg:is_installed() then
			pkg:install()
		end
	end
end)

-- per-server overrides (everything else comes from nvim-lspconfig)
vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
		},
	},
})

vim.lsp.config("ruff", {
	-- let basedpyright own hover, ruff handles lint/format
	on_attach = function(client) client.server_capabilities.hoverProvider = false end,
})

vim.lsp.config("basedpyright", {
	settings = {
		basedpyright = {
			analysis = {
				-- the default ("recommended") flags every missing type hint, which buries
				-- real errors; "standard" reports actual type errors only.
				-- a project can still override this in pyproject.toml [tool.basedpyright]
				typeCheckingMode = "standard",
			},
		},
	},
})

vim.lsp.enable(vim.tbl_keys(servers))

-- completion: built-in, auto-triggered
-- <Tab>/<S-Tab> cycle, <C-y> accept, <C-e> dismiss
vim.opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }

vim.keymap.set("i", "<Tab>", function()
	return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true })
vim.keymap.set("i", "<S-Tab>", function()
	return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true })

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("user_lsp", { clear = true }),
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if not client then return end
		local buf = args.buf

		if client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
		end

		-- show a function's arguments when typing ( or , inside its call.
		-- it closes as you type; <C-s> (insert mode) brings it back
		if client:supports_method("textDocument/signatureHelp") then
			vim.api.nvim_create_autocmd("InsertCharPre", {
				group = vim.api.nvim_create_augroup("user_sig_help_" .. buf, { clear = true }),
				buffer = buf,
				callback = function()
					if vim.v.char == "(" or vim.v.char == "," then
						vim.schedule(function()
							vim.lsp.buf.signature_help({ focusable = false, silent = true })
						end)
					end
				end,
			})
		end

		-- neovim already maps: K hover, grn rename, gra code action, grr references,
		-- gri implementation, grt type def, gO symbols, <C-s> signature help (insert),
		-- [d ]d prev/next diagnostic, <C-w>d diagnostic float
		local function map(m, k, v, desc)
			vim.keymap.set(m, k, v, { buffer = buf, silent = true, desc = desc })
		end
		map("n", "gd", vim.lsp.buf.definition, "goto definition (<C-o> to jump back)")
		map("n", "gp", function() require("fzf-lua").lsp_definitions({ jump1 = false }) end, "peek definition")
		map("n", "gD", vim.lsp.buf.declaration, "goto declaration")
		map({ "n", "v" }, "<leader>cf", function() vim.lsp.buf.format({ async = true }) end, "format")
		map("n", "<leader>ci", function()
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
		end, "toggle inlay hints")
		map("n", "<leader>e", vim.diagnostic.open_float, "line diagnostics")
		map("n", "<leader>D", function() require("fzf-lua").diagnostics_workspace() end, "all diagnostics")
		map("n", "<leader>S", function() require("fzf-lua").lsp_document_symbols() end, "symbols")
	end,
})
