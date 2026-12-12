return {
	workspace_required = true,
	init_options = {
		config = vim.fs.joinpath(vim.env.XDG_CONFIG_HOME or vim.fs.joinpath(vim.env.HOME, ".config"), "typos.toml"),
		diagnosticSeverity = "Hint",
	},
}
