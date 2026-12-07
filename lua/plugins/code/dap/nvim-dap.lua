local debuggers = {
	lua = {
		adapter = {
			type = "executable",
			command = "node",
			args = {
				vim.env.LOCAL_LUA_DEBUG_ADAPTER or vim.fs.joinpath(
					vim.fn.stdpath("data"),
					"mason/share/local-lua-debugger-vscode/extension/debugAdapter.js"
				),
			},
		},
		configurations = {
			{
				type = "lua",
				request = "launch",
				name = "Launch current file",
				program = "${file}",
				cwd = "${workspaceFolder}",
			},
			{
				type = "lua",
				request = "attach",
				name = "Attach to process",
				connect = { host = "127.0.0.1", port = 4711 },
			},
		},
	},
	python = {
		adapter = { type = "executable", command = "python", args = { "-m", "debugpy.adapter" } },
		configurations = {
			{
				type = "python",
				request = "launch",
				name = "Launch current file",
				program = "${file}",
				cwd = "${workspaceFolder}",
				console = "integratedTerminal",
				justMyCode = true,
			},
			{
				type = "python",
				request = "attach",
				name = "Attach to debugpy",
				connect = { host = "127.0.0.1", port = 5678 },
				justMyCode = true,
			},
		},
	},
	c = {
		adapter_name = "codelldb",
		adapter = {
			type = "server",
			port = "${port}",
			executable = { command = "codelldb", args = { "--port", "${port}" } },
		},
		configurations = {
			{
				type = "codelldb",
				request = "launch",
				name = "Launch executable",
				program = function()
					return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
				end,
				cwd = "${workspaceFolder}",
				stopOnEntry = false,
			},
			{
				type = "codelldb",
				request = "attach",
				name = "Attach to process",
				pid = function()
					return require("dap.utils").pick_process()
				end,
				cwd = "${workspaceFolder}",
			},
		},
	},
	cpp = { configurations = "c" },
	rust = { configurations = "c" },
}

local config = function()
	vim.api.nvim_set_hl(0, "DapBreakpoint", { fg = "#e53935" })
	vim.api.nvim_set_hl(0, "DapBreakpointCondition", { fg = "#e53935" })
	vim.api.nvim_set_hl(0, "DapLogPoint", { fg = "#81c784" })
	vim.api.nvim_set_hl(0, "DapStopped", { fg = "#e53935" })

	local signs = {
		{ name = "DapBreakpoint", text = "●", texthl = "DapBreakpoint", linehl = "", numhl = "" },
		{ name = "DapBreakpointCondition", text = "◉", texthl = "DapBreakpointCondition", linehl = "", numhl = "" },
		{ name = "DapLogPoint", text = "◆", texthl = "DapLogPoint", linehl = "", numhl = "" },
		{ name = "DapStopped", text = "→", texthl = "DapStopped", linehl = "", numhl = "" },
	}
	for _, sign in ipairs(signs) do
		vim.fn.sign_define(sign.name, {
			text = sign.text,
			texthl = sign.texthl,
			linehl = sign.linehl,
			numhl = sign.numhl,
		})
	end
	local dap = require("dap")
	for name, debugger in pairs(debuggers) do
		if debugger.adapter then
			dap.adapters[debugger.adapter_name or name] = debugger.adapter
		end
		local configurations = debugger.configurations
		if type(configurations) == "string" then
			configurations = debuggers[configurations].configurations
		end
		dap.configurations[name] = vim.deepcopy(configurations)
	end
	require("lazy").load({ plugins = { "nvim-dap-ui" } })
end

local keys = {
	{
		"<leader>dc",
		function()
			require("dap").continue()
		end,
		mode = "n",
		desc = "Start/continue debugger",
	},
	{
		"<leader>ds",
		function()
			require("dap").step_over()
		end,
		mode = "n",
		desc = "Step over in debugger",
	},
	{
		"<leader>di",
		function()
			require("dap").step_into()
		end,
		mode = "n",
		desc = "Step into in debugger",
	},
	{
		"<leader>do",
		function()
			require("dap").step_out()
		end,
		mode = "n",
		desc = "Step out of debugger",
	},
	{
		"<leader>db",
		function()
			require("dap").toggle_breakpoint()
		end,
		mode = "n",
		desc = "Toggle breakpoint in debugger",
	},
	{
		"<leader>dB",
		function()
			require("dap").set_breakpoint(vim.fn.input("Condition: "))
		end,
		mode = "n",
		desc = "Conditional breakpoint in debugger",
	},
	{
		"<leader>de",
		function()
			require("dapui").eval()
		end,
		mode = { "n", "v" },
		desc = "Evaluate expression",
	},
	{
		"<leader>dr",
		function()
			require("dap").repl.toggle()
		end,
		mode = "n",
		desc = "Toggle debugger REPL",
	},
	{
		"<leader>dq",
		function()
			require("dap").terminate()
		end,
		mode = "n",
		desc = "Terminate debugger",
	},
}

return {
	"mfussenegger/nvim-dap",
	dependencies = {
		"nvim-neotest/nvim-nio",
	},

	config = config,
	keys = keys,
}
