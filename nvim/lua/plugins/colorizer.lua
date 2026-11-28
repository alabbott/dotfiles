require("colorizer").setup({
	filetypes = { "*" },
	options = {
		parsers = {
			names = { enable = false }, -- "Name" codes like Blue
			hex = { default = true }, -- #RGB, #RRGGBB, #RRGGBBAA, ...
			rgb = { enable = true }, -- CSS rgb() and rgba() functions
			hsl = { enable = true }, -- CSS hsl() and hsla() functions
		},
	},
})
