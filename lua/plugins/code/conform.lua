local formatters = {
	stylua = { filetypes = { "lua" } },
	["google-java-format"] = { filetypes = { "java" } },
	nixfmt = { filetypes = { "nix" } },
	black = { filetypes = { "python" } },
	gofmt = { filetypes = { "go" } },
	ktfmt = { filetypes = { "kotlin" } },
	rustfmt = { filetypes = { "rust" } },
	fourmolu = { filetypes = { "haskell" } },
	clang_format = {
		filetypes = { "c", "cpp" },
		opts = { append_args = { "--style=file", "--fallback-style=LLVM" } },
	},
	shfmt = {
		filetypes = { "sh" },
		opts = { append_args = { "-i", "4" } },
	},
	prettier = { filetypes = { "javascript", "markdown", "json", "yaml" } },
	trim_whitespace = { filetypes = { "*" } },
}

local formatters_by_ft, formatter_opts = {}, {}
for name, formatter in pairs(formatters) do
	for _, filetype in ipairs(formatter.filetypes) do
		assert(not formatters_by_ft[filetype], "Multiple formatters for " .. filetype)
		formatters_by_ft[filetype] = { name }
	end
	if formatter.opts then
		formatter_opts[name] = formatter.opts
	end
end

local opts = {
	formatters_by_ft = formatters_by_ft,
	notify_on_error = true,
	formatters = formatter_opts,
}

local keys = {
	{
		"<leader>cf",
		function()
			require("conform").format({ async = true, lsp_format = "fallback" })
		end,
		mode = { "n", "v" },
		desc = "Format buffer",
	},
}

return {
	"stevearc/conform.nvim",

	event = { "BufReadPre", "BufNewFile" },
	cmd = { "ConformInfo" },

	opts = opts,
	keys = keys,
}
