local imports = {}

local function collect_imports(dir, prefix, root)
	local handle = vim.uv.fs_scandir(dir)
	if not handle then
		return
	end

	local entries = {}
	while true do
		local name, entry_type = vim.uv.fs_scandir_next(handle)
		if not name then
			break
		end
		entries[#entries + 1] = { name = name, type = entry_type }
	end

	table.sort(entries, function(a, b)
		return a.name < b.name
	end)

	local has_specs = false
	for _, entry in ipairs(entries) do
		if entry.type == "file" and entry.name:match("%.lua$") and entry.name ~= "init.lua" then
			if root then
				imports[#imports + 1] = { import = prefix .. "." .. entry.name:sub(1, -5) }
			else
				has_specs = true
			end
		end
	end
	if has_specs then
		imports[#imports + 1] = { import = prefix }
	end

	for _, entry in ipairs(entries) do
		if entry.type == "directory" then
			collect_imports(dir .. "/" .. entry.name, prefix .. "." .. entry.name, false)
		end
	end
end

local root = vim.fn.fnamemodify(debug.getinfo(1).source:sub(2), ":h")
collect_imports(root, "plugins", true)

return imports
