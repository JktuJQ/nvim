local opts = {
	max_output_lines = 100,
	image_memory_mb = 100,
	native = {
		enabled = true,
		path = nil,
		workers = 0,
	},
	auto_venv = true,

	fetch_fonts = true,

	keymaps = {
		run_advance = { lhs = "<S-CR>" },
		run_stay = { lhs = "<C-CR>" },
		run_all = { lhs = "<localleader>rA" },
		run_above = { lhs = "<localleader>ra" },
		run_below = { lhs = "<localleader>rb" },

		add_above = { lhs = "<localleader>aa" },
		add_below = { lhs = "<localleader>ab" },
		delete_cell = { lhs = "<localleader>dd" },

		to_markdown = { lhs = "<localleader>tm" },
		to_code = { lhs = "<localleader>tc" },

		move_up = { lhs = "<C-k>" },
		move_down = { lhs = "<C-j>" },
		prev_cell = { lhs = "[c" },
		next_cell = { lhs = "]c" },

		pick_kernel = { lhs = "<localleader>fk" },
		start_kernel = { lhs = "<localleader>ks" },
		stop_kernel = { lhs = "<localleader>kq" },
		interrupt_kernel = { lhs = "<localleader>ki" },
		restart_kernel = { lhs = "<localleader>kr" },

		expand_output = { lhs = "<localleader>oz" },
		hide_output = { lhs = "<localleader>oh" },
		clear_output = { lhs = "<localleader>oc" },
		clear_all = { lhs = "<localleader>oC" },
		enter_output_dn = { lhs = "<localleader>o" },
		enter_output_up = { lhs = "<localleader>O" },

		next_image = { lhs = "]i" },
		prev_image = { lhs = "[i" },
		save_image = { lhs = "<localleader>si" },
		delete_image = { lhs = "<localleader>di" },
		open_link = { lhs = "gx" },

		refresh = { lhs = "<localleader>R" },
	},

	remote = {},
	explorer_keys = { "<localleader>e" },
	explorer_cwd_keys = { "<localleader>E" },
	terminal_keys = { "<c-/>" },
	pick_keys = {
		files = { "<localleader>ff" },
		grep = { "<localleader>fg" },
	},
}

return {
	"sheng-tse/jupynvim",

	opts = opts,
}
