local init = function()
	vim.api.nvim_create_autocmd("BufEnter", {
		nested = true,
		callback = function(args)
			local path = vim.api.nvim_buf_get_name(args.buf)
			if vim.fn.isdirectory(path) == 1 then
				require("lazy").load({ plugins = { "oil.nvim" } })
				require("oil").open(path)
				return true
			end
		end,
	})
end

local opts = {
	skip_confirm_for_simple_edits = true,
	view_options = {
		show_hidden = true,
	},
	keymaps = {
		["<CR>"] = "actions.select",
		["<C-c>"] = "actions.close",
		["<C-p>"] = "actions.preview",
		["-"] = "actions.parent",
		["_"] = "actions.open_cwd",
		["`"] = "actions.cd",
		["~"] = "actions.tcd",
		["cs"] = "actions.change_sort",
		["ox"] = "actions.open_external",
		["th"] = "actions.toggle_hidden",
	},
	float = {
		border = "rounded",
	},
	columns = {
		"icon",
	},
	confirmation = {
		border = "rounded",
	},
}

local keys = {
	{
		"<leader>o",
		function()
			require("oil").open_float()
		end,
		mode = "n",
		desc = "Open Oil file explorer in float",
	},
}

return {
	"stevearc/oil.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },

	cmd = { "Oil" },

	init = init,
	opts = opts,
	keys = keys,
}
