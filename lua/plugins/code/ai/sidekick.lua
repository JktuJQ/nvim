local opts = {
	nes = {
		enabled = true,
	},

	cli = {
		mux = {
			enabled = true,
			backend = "zellij",
		},
		win = {
			config = function(terminal)
				local is_open = terminal.is_open
				terminal.is_open = function(self)
					if is_open(self) and vim.api.nvim_win_get_buf(self.win) == self.buf then
						return true
					end

					-- Moving a split to a new tab creates a new window ID.
					local wins = self.buf and vim.fn.win_findbuf(self.buf) or {}
					if #wins > 0 then
						self.win = wins[1]
						vim.w[self.win].sidekick_cli = self.tool
						vim.w[self.win].sidekick_session_id = self.id
						return true
					end
					return false
				end
			end,
			split = {
				width = 0.3,
			},
		},
	},

	prompts = {
		refactor = "Can you refactor {this} to adhere to the codebase style and to be more mantainable?",
		security = "Are there any security vulnerabilities in {this}?",
	},
}

local keys = {
	-- NES
	{
		"<leader>an",
		function()
			local nes = require("sidekick.nes")
			nes.toggle()
			vim.notify("NES: " .. (nes.enabled and "enabled" or "disabled"), vim.log.levels.INFO)
		end,
		mode = "n",
		desc = "Toggle NES",
	},
	{
		"<leader>ann",
		function()
			require("sidekick.nes").update()
		end,
		mode = "n",
		desc = "Toggle NES",
	},
	{
		"<leader>ans",
		function()
			require("sidekick.nes").have()
		end,
		mode = "n",
		desc = "Check for NES suggestions",
	},
	{
		"<leader>aj",
		function()
			require("sidekick.nes").jump()
		end,
		mode = "n",
		desc = "NES jump to next suggestion",
	},
	{
		"<leader>aa",
		function()
			require("sidekick.nes").apply()
		end,
		mode = "n",
		desc = "NES apply suggestion",
	},

	-- CLI
	{
		"<leader>ai",
		function()
			require("sidekick.cli").toggle()
		end,
		mode = "n",
		desc = "Toggle AI CLI",
	},
	{
		"<leader>ais",
		function()
			require("sidekick.cli").select()
		end,
		desc = "Select CLI",
	},
	{
		"<leader>ad",
		function()
			require("sidekick.cli").close()
		end,
		mode = "n",
		desc = "Detach/close CLI session",
	},

	-- send context
	{
		"<leader>ast",
		function()
			require("sidekick.cli").send({ msg = "{this}", focus = false })
		end,
		mode = { "n", "v" },
		desc = "Send 'this'",
	},
	{
		"<leader>asv",
		function()
			require("sidekick.cli").send({ msg = "{selection}", focus = false })
		end,
		mode = "v",
		desc = "Send selection",
	},
	{
		"<leader>asl",
		function()
			require("sidekick.cli").send({ msg = "{line}", focus = false })
		end,
		mode = "n",
		desc = "Send current line",
	},
	{
		"<leader>asF",
		function()
			require("sidekick.cli").send({ msg = "{file}", focus = false })
		end,
		mode = "n",
		desc = "Send current file",
	},
	{
		"<leader>asf",
		function()
			require("sidekick.cli").send({ msg = "{function}", focus = false })
		end,
		mode = "n",
		desc = "Send function under cursor",
	},
	{
		"<leader>asc",
		function()
			require("sidekick.cli").send({ msg = "{class}", focus = false })
		end,
		mode = "n",
		desc = "Send class under cursor",
	},
	{
		"<leader>asd",
		function()
			require("sidekick.cli").send({ msg = "{diagnostics}", focus = false })
		end,
		mode = "n",
		desc = "Send diagnostics for current file",
	},
	{
		"<leader>asD",
		function()
			require("sidekick.cli").send({ msg = "{diagnostics_all}", focus = false })
		end,
		mode = "n",
		desc = "Send all diagnostics",
	},

	-- prompts
	{
		"<leader>asp",
		function()
			local cli = require("sidekick.cli")
			cli.prompt({
				cb = function(_, text)
					if text then
						cli.send({ text = text, focus = false })
					end
				end,
			})
		end,
		mode = "n",
		desc = "Select and send prompt",
	},
}

return {
	{
		"folke/sidekick.nvim",
		version = "*",
		dependencies = {
			"zbirenbaum/copilot.lua",
		},

		opts = opts,
		keys = keys,
	},
	{
		"folke/snacks.nvim",
		optional = true,

		opts = {
			picker = {
				actions = {
					sidekick_send = function(...)
						return require("sidekick.cli.picker.snacks").send(...)
					end,
				},
				win = {
					input = {
						keys = {
							["<A-s>"] = { "sidekick_send", mode = { "n", "i" } },
						},
					},
				},
			},
		},
	},
}
