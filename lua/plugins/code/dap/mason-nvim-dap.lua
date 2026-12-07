local opts = {
	ensure_installed = {},
	automatic_installation = false,
}

return {
	"jay-babu/mason-nvim-dap.nvim",
	dependencies = {
		"williamboman/mason.nvim",
		"mfussenegger/nvim-dap",
	},
	cmd = { "DapInstall", "DapUninstall" },

	opts = opts,
}
