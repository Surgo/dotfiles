return {
	workspace_required = true,
	init_options = {
		config = vim.fs.joinpath(vim.fn.stdpath("config"), "typos.toml"),
		diagnosticSeverity = "Hint",
	},
}
