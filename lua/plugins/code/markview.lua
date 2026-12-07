local opts = {
	preview = {
		icon_provider = "devicons",
	},
}

return {
	"OXY2DEV/markview.nvim",
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
		"nvim-tree/nvim-web-devicons",

	},

	ft = { "markdown", "quarto", "rmd", "typst", "asciidoc" },
	cmd = { "Markview" },

	opts = opts,
}
