require("mason-tool-installer").setup({
	ensure_installed = {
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
	},
	integrations = {
		["mason-null-ls"] = false,
	},
	auto_update = true,
	run_on_start = true,
	start_delay = 1000,
	debounce_hours = 4,
})
