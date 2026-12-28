local tools = {
	-- Debuggers
	"codelldb",
	"debugpy",
	-- Formatters
	"prettier",
	"shfmt",
	"yamlfmt",
	-- Linters
	"actionlint",
	"hadolint",
	"mypy",
	"shellcheck",
	"yamllint",
}

require("mason-tool-installer").setup({
	ensure_installed = tools,
	integrations = {
		["mason-null-ls"] = false,
	},
	auto_update = true,
	run_on_start = not vim.g.dotfiles_check,
	start_delay = 1000,
	debounce_hours = 4,
})

return tools
