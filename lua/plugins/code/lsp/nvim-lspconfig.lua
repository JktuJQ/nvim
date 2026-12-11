local servers = {
	lua_ls = {
		settings = {
			Lua = {
				runtime = { version = "LuaJIT" },
				diagnostics = {
					globals = { "vim" },
					disable = { "undefined-global" },
				},
				workspace = {
					library = function()
						return vim.api.nvim_get_runtime_file("", true)
					end,
					checkThirdParty = false,
					maxPreload = 100000,
					preloadFileSize = 1000,
				},
				telemetry = { enable = false },
				format = { enable = true },
				hint = { enable = true },
			},
		},
	},
	nixd = {
		settings = {
			nixd = {
				formatting = {
					command = { "nixfmt" },
				},
			},
		},
		before_init = function(_, config)
			local root = config.root_dir
			if not root or not vim.uv.fs_stat(vim.fs.joinpath(root, "flake.nix")) then
				return
			end

			local inputs = "(builtins.getFlake " .. vim.json.encode(root) .. ").inputs"
			local pkgs = "(inputs.nixpkgs.legacyPackages.${builtins.currentSystem} or (import <nixpkgs> {}))"
			config.settings = vim.deepcopy(config.settings)
			config.settings.nixd.nixpkgs = {
				expr = "let inputs = " .. inputs .. "; in " .. pkgs,
			}
			config.settings.nixd.options = {
				home_manager = {
					expr = "let inputs = "
						.. inputs
						.. "; in if inputs ? home-manager then (inputs.home-manager.lib.homeManagerConfiguration { pkgs = "
						.. pkgs
						.. "; modules = []; }).options else {}",
				},
			}
		end,
	},
	basedpyright = {
		settings = {
			basedpyright = {
				analysis = {
					autoSearchPaths = true,
					diagnosticMode = "openFilesOnly",
					useLibraryCodeForTypes = true,
					typeCheckingMode = "basic",
					indexing = true,
				},
			},
		},
	},
	clangd = {
		cmd = { "clangd", "--background-index", "--clang-tidy", "--completion-style=detailed" },
		capabilities = {
			offsetEncoding = "utf-8",
		},
	},
	jdtls = {
		on_init = function()
			local group = vim.api.nvim_create_augroup("JdtlsClassFiles", { clear = true })
			vim.api.nvim_create_autocmd("BufReadCmd", {
				group = group,
				pattern = "jdt://*",
				callback = function(args)
					local source = vim.fn.bufnr("#")
					local clients = vim.lsp.get_clients({ bufnr = source, name = "jdtls" })
					if #clients == 0 then
						clients = vim.lsp.get_clients({ name = "jdtls" })
					end
					if #clients ~= 1 then
						vim.notify("Cannot identify the JDTLS client for " .. args.match, vim.log.levels.ERROR)
						return
					end

					local client = clients[1]
					local result, err =
						client:request_sync("java/classFileContents", { uri = args.match }, 5000, source)
					if err or not result or result.err or type(result.result) ~= "string" then
						vim.notify(
							"Cannot open " .. args.match .. ": " .. vim.inspect(err or (result and result.err)),
							vim.log.levels.ERROR
						)
						return
					end

					vim.bo[args.buf].buftype = "nofile"
					vim.bo[args.buf].swapfile = false
					vim.api.nvim_buf_set_lines(
						args.buf,
						0,
						-1,
						false,
						vim.split(result.result:gsub("\r\n", "\n"), "\n", { plain = true })
					)
					vim.bo[args.buf].modifiable = false
					vim.bo[args.buf].filetype = "java"
					vim.lsp.buf_attach_client(args.buf, client.id)
				end,
			})
		end,
		cmd = function(dispatchers, config)
			local root = vim.fs.normalize(config.root_dir or vim.fn.getcwd())
			local project = vim.fn.fnamemodify(root, ":t") .. "-" .. vim.fn.sha256(root):sub(1, 12)
			local data_dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", "projects", project)
			local cmd = { "jdtls", "-data", data_dir }
			config.cmd = cmd
			return vim.lsp.rpc.start(cmd, dispatchers, {
				cwd = root,
				env = config.cmd_env,
				detached = config.detached,
			})
		end,
		init_options = {
			extendedClientCapabilities = { classFileContentsSupport = true },
		},
		before_init = function(params, config)
			params.initializationOptions = vim.tbl_deep_extend("force", params.initializationOptions or {}, {
				settings = config.settings,
			})
		end,
		settings = {
			java = {
				jdt = { ls = { androidSupport = { enabled = true } } },
				configuration = { updateBuildConfiguration = "automatic" },
				import = {
					gradle = { enabled = true, wrapper = { enabled = true } },
					maven = { enabled = true },
				},
				eclipse = { downloadSources = true },
				maven = { downloadSources = true },
				signatureHelp = { enabled = true },
				inlayHints = { parameterNames = { enabled = "literals" } },
				format = { enabled = true },
				completion = {
					importOrder = { "java", "javax", "org", "com" },
				},
			},
		},
	},
	rust_analyzer = {
		settings = {
			["rust-analyzer"] = {
				cargo = {
					loadOutDirsFromCheck = true,
				},
				procMacro = { enable = true },
				checkOnSave = true,
				diagnostics = {
					enable = true,
				},
				inlayHints = {
					bindingModeHints = { enable = true },
					closureReturnTypeHints = { enable = "always" },
					lifetimeElisionHints = { enable = "always" },
					parameterHints = { enable = true },
					reborrowHints = { enable = "always" },
				},
			},
		},
	},
	hls = {
		settings = {
			haskell = {
				formattingProvider = "fourmolu",
				plugin = {
					hlint = { enable = true },
				},
			},
		},
	},
	texlab = {
		settings = {
			texlab = {
				build = {
					executable = "latexmk",
					args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
					onSave = true,
				},
				forwardSearch = {
					executable = "zathura",
					args = { "--synctex-forward", "%l:1:%f", "%p" },
				},
				chktex = {
					onOpenAndSave = true,
				},
			},
		},
	},
}

local augroup = vim.api.nvim_create_augroup("UserLspConfig", { clear = true })

local on_attach = function(client, bufnr)
	if client.server_capabilities.inlayHintProvider then
		vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
	end
end

local config = function()
	vim.diagnostic.config({
		virtual_text = {
			prefix = "●",
			spacing = 4,
			source = true,
		},
		signs = {
			text = {
				[vim.diagnostic.severity.ERROR] = "󰅚 ",
				[vim.diagnostic.severity.WARN] = "󰀪 ",
				[vim.diagnostic.severity.INFO] = "󰋽 ",
				[vim.diagnostic.severity.HINT] = "󰌶 ",
			},
		},
		underline = true,
		update_in_insert = false,
		severity_sort = true,
		float = {
			border = "rounded",
			source = true,
		},
	})

	vim.api.nvim_create_autocmd("LspAttach", {
		group = augroup,
		callback = function(args)
			local client = vim.lsp.get_client_by_id(args.data.client_id)
			if client then
				on_attach(client, args.buf)
			end
		end,
	})

	local workspace = servers.lua_ls.settings.Lua.workspace
	if type(workspace.library) == "function" then
		workspace.library = workspace.library()
	end

	local capabilities = vim.lsp.protocol.make_client_capabilities()
	local has_blink, blink = pcall(require, "blink.cmp")
	if has_blink then
		capabilities = blink.get_lsp_capabilities(capabilities)
	end

	for server_name, server_config in pairs(servers) do
		vim.lsp.config(
			server_name,
			vim.tbl_deep_extend("force", {
				capabilities = capabilities,
			}, server_config)
		)
	end
	vim.lsp.enable(vim.tbl_keys(servers))
end

local keys = {
	{
		"<leader>li",
		function()
			vim.cmd("checkhealth vim.lsp")
		end,
		mode = "n",
		desc = "LSP Info",
	},
	{
		"<leader>lr",
		function()
			vim.cmd("lsp restart")
		end,
		mode = "n",
		desc = "Restart LSP",
	},
	{
		"<leader>ll",
		function()
			local state_path = vim.fn.stdpath("state")
			local log_path = vim.fs.joinpath(state_path, "lsp.log")
			vim.cmd(string.format("split %s", log_path))
		end,
		mode = "n",
		desc = "Open LSP log",
	},
	{
		"<leader>le",
		function()
			vim.diagnostic.open_float()
		end,
		mode = "n",
		desc = "Show line diagnostics",
	},
	{
		"[d",
		function()
			vim.diagnostic.jump({ count = -1, float = true })
		end,
		mode = "n",
		desc = "Prev diagnostic",
	},
	{
		"]d",
		function()
			vim.diagnostic.jump({ count = 1, float = true })
		end,
		mode = "n",
		desc = "Next diagnostic",
	},
	{
		"H",
		function()
			vim.lsp.buf.hover()
		end,
		mode = "n",
		desc = "Hover documentation",
	},
	{
		"<leader>rn",
		function()
			vim.lsp.buf.rename()
		end,
		mode = "n",
		desc = "Rename symbol",
	},
	{
		"<leader>la",
		function()
			vim.lsp.buf.code_action()
		end,
		mode = "n",
		desc = "Code action",
	},
	{
		"<leader>lf",
		function()
			vim.lsp.buf.format({ async = true })
		end,
		mode = "n",
		desc = "Format document",
	},
}

return {
	"neovim/nvim-lspconfig",
	event = {
		"BufReadPre",
		"BufNewFile",
		{
			event = "FileType",
			pattern = { "lua", "nix", "python", "c", "cpp", "java", "rust", "haskell", "tex" },
		},
	},

	config = config,
	keys = keys,
}
