local opts = {
	panel = {
		position = "left",
		height = 9,
		width = 35,
		listing = "tree",
		icons = true,
		progress = true,
	},
	layout = "split",
	context = "full",
	wrap = false,
	diff_counter = true,
	cursorline_tint = true,
	deep_diff = {
		enabled = true,
		granularity = "word",
		similarity_threshold = 0.5,
	},
	history = { position = "bottom", height = 10, width = 40 },
	keymaps = {
		prev_hunk = "[h",
		next_hunk = "]h",

		prev_file = "[f",
		next_file = "]f",
		first_file = "gg",
		last_file = "G",

		prev_section = "[[",
		next_section = "]]",

		scroll_up = false,
		scroll_down = false,

		select = "<CR>",

		toggle_listing = "i",
		close_node = "q",
		close_all = "Q",
		open_all = "O",
		close = "<Tab>q",

		toggle_panel = "<C-e>",
		toggle_layout = "<localleader>ttl",
		refresh = "<localleader>R",
		toggle_fold = "za",

		less_context = "c-",
		more_context = "c=",

		stage = "s",
		unstage = "u",
		stage_all = "S",
		unstage_all = "U",
		discard = "d",

		toggle_local = "W",
		commit_preview = "P",
		commit = "gC",

		edit_file = "gf",
		goto_file = "gF",

		prev_conflict = "[c",
		next_conflict = "]c",

		prev_marker = "[m",
		next_marker = "]m",

		choose_ours = "<localleader>o",
		choose_theirs = "<localleader>t",
		choose_base = "<localleader>b",
		choose_all = "<localleader>a",
		choose_none = "<localleader>n",

		prev_unviewed = "[u",
		next_unviewed = "]u",
		toggle_viewed = "v",

		prev_thread = "[t",
		next_thread = "]t",
		toggle_thread = "zt",
		resolve_thread = "rt",

		comment = "c",
		reply = "a",
		delete_comment = "d",

		overview = "<localleader>O",
		review_submit = "rs",
		review_discard = "rd",
	},
}

local function pick_revision(root, title, callback)
	vim.ui.select({ "Branches", "Commits" }, { prompt = title .. ": choose revision type" }, function(kind)
		if not kind then
			return
		end
		local options = {
			cwd = root,
			title = title,
			confirm = function(picker, item)
				if not item then
					return
				end
				local revision = item.branch or item.commit
				picker:close()
				if revision then
					vim.schedule(function()
						callback(revision)
					end)
				end
			end,
		}
		vim.schedule(function()
			if kind == "Branches" then
				options.all = true
				Snacks.picker.git_branches(options)
			else
				Snacks.picker.git_log(options)
			end
		end)
	end)
end
local function choose_revision()
	local root, err = require("differ.git").target_root()
	if not root then
		vim.notify(err or "Not inside a Git repository", vim.log.levels.WARN)
		return
	end
	local choices = {
		"HEAD → working tree",
		"Base branch → working tree",
		"Revision → working tree",
		"Compare two revisions",
	}
	local function open(revision)
		vim.api.nvim_cmd({ cmd = "Differ", args = { revision } }, {})
	end
	vim.ui.select(choices, { prompt = "Review changes" }, function(choice)
		if choice == choices[1] then
			open("HEAD")
		elseif choice == choices[2] then
			open("base")
		elseif choice == choices[3] then
			pick_revision(root, "Select revision", open)
		elseif choice == choices[4] then
			pick_revision(root, "Select base revision", function(base)
				pick_revision(root, "Select target revision", function(target)
					open(base .. "..." .. target)
				end)
			end)
		end
	end)
end

local keys = {
	{
		"<leader>grl",
		"<cmd>Differ<cr>",
		desc = "Review local Git changes",
	},
	{
		"<localleader>cr",
		choose_revision,
		ft = { "differdiff", "differpanel" },
		desc = "Choose what to review",
	},

	{
		"<leader>gm",
		"<cmd>Differ mergetool<cr>",
		desc = "Resolve Git conflicts",
	},

	{
		"<leader>grp",
		"<cmd>Differ pr list<cr>",
		desc = "Review GitHub PRs",
	},
}

return {
	"undont/differ.nvim",

	cmd = { "Differ" },

	opts = opts,
	keys = keys,
}
