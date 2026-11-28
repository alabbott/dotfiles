-- nvim-treesitter (main branch): installs parsers, neovim does the highlighting
-- needs the tree-sitter cli + a c compiler (brew install tree-sitter-cli)

local parsers = {
	"bash", "c", "css", "cpp", "go", "html", "java", "javascript", "json", "lua",
	"markdown", "markdown_inline", "python", "rust", "tsx", "typescript",
}

-- async, no-op for parsers that are already installed
require("nvim-treesitter").install(parsers)

-- start treesitter for any filetype that has a parser available
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
	callback = function(args)
		if pcall(vim.treesitter.start, args.buf) then
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})
