local opts = {
	ensure_installed = {},
	automatic_enable = false,
}

return {
	"williamboman/mason-lspconfig.nvim",
	dependencies = {
		"williamboman/mason.nvim",
		"neovim/nvim-lspconfig",
	},
	cmd = { "LspInstall", "LspUninstall" },

	opts = opts,
}
