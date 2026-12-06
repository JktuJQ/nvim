local opts = {
	enabled = true,
	replace_netrw = false,
	trash = true,
	win = {
		style = "sidebar",
		position = "left",
		width = 30,
	},
}

local function move_split(direction)
	return function()
		local root = vim.api.nvim_win_get_config(0).win
		if not root or not vim.api.nvim_win_is_valid(root) then
			return
		end
		local target
		vim.api.nvim_win_call(root, function()
			vim.cmd.wincmd(direction)
			target = vim.api.nvim_get_current_win()
		end)
		if target and target ~= root and vim.api.nvim_win_is_valid(target) then
			vim.api.nvim_set_current_win(target)
		end
	end
end

local function no_preview() end

local keys = {
	{
		"<C-e>",
		function()
			Snacks.explorer()
		end,
		mode = "n",
		desc = "Toggle explorer",
	},
}

return {
	"folke/snacks.nvim",

	opts = {
		explorer = opts,
		picker = {
			sources = {
				explorer = {
					layout = { preview = false },
					win = {
						input = { keys = { ["<A-p>"] = no_preview, ["<A-z>"] = no_preview } },
						list = {
							keys = {
								["<C-h>"] = { move_split("h"), desc = "Go to left split" },
								["<C-j>"] = { move_split("j"), desc = "Go to lower split" },
								["<C-k>"] = { move_split("k"), desc = "Go to upper split" },
								["<C-l>"] = { move_split("l"), desc = "Go to right split" },
								["<C-p>"] = no_preview,
								["<A-p>"] = no_preview,
								["<A-z>"] = no_preview,
								["P"] = no_preview,
							},
						},
					},
				},
			},
		},
	},
	keys = keys,
}
