-- disable netrw at the very start of your init.lua
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- showing the tree of my current buffer from where i open up nvim-tree
vim.g.nvim_tree_respect_buf_cwd = 1

-- netrw is disabled above, so there is nothing to hijack.
require("nvim-tree").setup({
	hijack_netrw = false,
	update_focused_file = {
		enable = true,
		update_cwd = true,
	},
	renderer = {
		highlight_git = true,
		highlight_opened_files = "name",
		icons = {
			glyphs = {
				git = {
					unstaged = "!",
					renamed = "»",
					untracked = "?",
					deleted = "✘",
					staged = "✓",
					unmerged = "",
					ignored = "◌",
				},
			},
		},
	},
	git = {
		enable = true,
		ignore = false,
	},
})

local function open_nvim_tree()
	require("nvim-tree.api").tree.open()
end
if #vim.api.nvim_list_uis() > 0 then
	vim.api.nvim_create_autocmd({ "VimEnter" }, { callback = open_nvim_tree })
end
vim.api.nvim_create_autocmd("BufEnter", {
	nested = true,
	callback = function()
		if #vim.api.nvim_list_wins() == 1 and require("nvim-tree.utils").is_nvim_tree_buf() then
			vim.cmd("quit")
		end
	end,
})
