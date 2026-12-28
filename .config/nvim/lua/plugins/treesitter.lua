local languages = {
	"astro",
	"awk",
	"bash",
	"comment",
	"cpp",
	"css",
	"csv",
	"diff",
	"dockerfile",
	"git_config",
	"git_rebase",
	"gitattributes",
	"gitcommit",
	"gitignore",
	"graphql",
	"hcl",
	"html",
	"htmldjango",
	"ini",
	"java",
	"javascript",
	"jinja",
	"jq",
	"jsdoc",
	"json",
	"jsonnet",
	"lua",
	"luadoc",
	"make",
	"markdown",
	"mermaid",
	"python",
	"requirements",
	"rust",
	"scss",
	"sql",
	"ssh_config",
	"svelte",
	"terraform",
	"toml",
	"typescript",
	"vim",
	"vimdoc",
	"xml",
	"yaml",
	"zsh",
}

if not vim.g.dotfiles_check then
	require("nvim-treesitter").install(languages)
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("TreesitterHighlight", { clear = true }),
	callback = function(event)
		pcall(vim.treesitter.start, event.buf)
	end,
})

return languages
