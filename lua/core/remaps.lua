local map = Snacks.keymap.set
local toggle = Snacks.toggle

-- convenience remaps
map("i", "kk", "<esc>", { desc = "Go to normal mode" })

map("t", "<C-Space>", "<C-\\><C-n>", { desc = "Go no normal mode from terminal" })

map("n", "yf", ":%y+<cr>", { desc = "Yank whole file" })
map("v", "p", "P", { desc = "Paste without register override", remap = true })

-- typing
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

-- movement
local better_jk = function(letter)
	return ("v:count == 0 ? 'g%s' : '%s'"):format(letter, letter)
end
map({ "n", "x" }, "j", better_jk("j"), { desc = "Down", expr = true, silent = true, remap = true })
map({ "n", "x" }, "k", better_jk("k"), { desc = "Up", expr = true, silent = true, remap = true })

map({ "n", "x" }, "<up>", "3k", { desc = "Up 3 lines", remap = true })
map({ "n", "x" }, "<down>", "3j", { desc = "Down 3 lines", remap = true })
map({ "n", "x" }, "<left>", "3h", { desc = "Left 3 symbols", remap = true })
map({ "n", "x" }, "<right>", "3l", { desc = "Right 3 symbols", remap = true })

map({ "n", "x" }, "<C-u>", "<C-u>zz", { desc = "Page up centered", remap = true })
map({ "n", "x" }, "<C-d>", "<C-d>zz", { desc = "Page down centered", remap = true })

-- selection
map("x", "<", "<gv")
map("x", ">", ">gv")

map("v", "J", ":m '>+1<CR>gv")
map("v", "K", ":m '<-2<CR>gv")
map("v", "H", "<gv")
map("v", "L", ">gv")

-- search
map({ "i", "n", "s" }, "<esc>", function()
	vim.cmd("noh")
	return "<esc>"
end, { expr = true, desc = "Escape and clear hlsearch" })

map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Next search result" })
map({ "x", "o" }, "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next search result" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Prev search result" })
map({ "x", "o" }, "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev search result" })

-- visuals
toggle.line_number():map("<leader>ttn")
toggle.option("relativenumber", { name = "Toggle relative number" }):map("<leader>ttnr")

toggle.option("wrap", { name = "Toggle wrap" }):map("<leader>ttw")
toggle.option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2, name = "Toggle conceal level" }):map("<leader>ttc")
toggle.option("showtabline", { off = 0, on = vim.o.showtabline > 0 and vim.o.showtabline or 2, name = "Toggle tabline" }):map("<leader>ttt")

-- diagnostics
toggle.diagnostics():map("<leader>tte")
toggle.option("spell", { name = "Toggle spelling check" }):map("<leader>tts")

-- splits
map("n", "<C-h>", "<C-w>h", { desc = "Go to left split", remap = true })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower split", remap = true })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper split", remap = true })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right split", remap = true })

map("n", "<C-up>", "<cmd>resize +2<cr>", { desc = "Increase split height", remap = true })
map("n", "<C-down>", "<cmd>resize -2<cr>", { desc = "Decrease split height", remap = true })
map("n", "<C-left>", "<cmd>vertical resize +2<cr>", { desc = "Increase split width", remap = true })
map("n", "<C-right>", "<cmd>vertical resize -2<cr>", { desc = "Decrease split width", remap = true })

map("n", "<C-->", "<C-w>s", { desc = "Split horizontally", remap = true })
map("n", "<C-\\>", "<C-w>v", { desc = "Split vertically", remap = true })
map("n", "<C-q>", "<C-w>c", { desc = "Close split", remap = true })

-- buffers
map("n", "<A-q>", function()
	Snacks.bufdelete()
end, { desc = "Delete buffer" })
map("n", "<A-o>", function()
	Snacks.bufdelete.other()
end, { desc = "Delete other buffers" })
map("n", "<A-i>", function()
	Snacks.bufdelete.invisible()
end, { desc = "Delete invisible buffers" })
map("n", "<A-d>", "<cmd>bd<cr>", { desc = "Delete buffer and window" })

-- tabs
map("n", "<tab>1", "<cmd>tabfirst<cr>", { desc = "Go to first tab" })
for tab = 2, 9 do
	map("n", "<tab>" .. tab, function()
		if tab <= vim.fn.tabpagenr("$") then
			vim.cmd.tabnext(tab)
		end
	end, { desc = "Go to tab " .. tab })
end
map("n", "<tab>0", "<cmd>tablast<cr>", { desc = "Go to last tab" })

map("n", "<tab>h", "<cmd>tabprevious<cr>", { desc = "Go to previous tab" })
map("n", "<tab>l", "<cmd>tabnext<cr>", { desc = "Go to next tab" })
map("n", "<tab>H", function()
	local tab = vim.fn.tabpagenr()
	if tab > 1 then
		vim.cmd.tabmove(tab - 2)
	end
end, { desc = "Move tab to the left" })
map("n", "<tab>L", function()
	local tab = vim.fn.tabpagenr()
	if tab < vim.fn.tabpagenr("$") then
		vim.cmd.tabmove(tab + 1)
	end
end, { desc = "Move tab to the right" })

map("n", "<tab><tab>", "<cmd>tabnew<cr>", { desc = "New tab" })
map("n", "<tab>q", "<cmd>tabclose<cr>", { desc = "Close tab" })
map("n", "<tab>qo", "<cmd>tabonly<cr>", { desc = "Close other tabs" })
