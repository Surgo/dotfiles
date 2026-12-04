vim.schedule(function()
	require("mason-null-ls").setup({
		automatic_installation = {
			exclude = {
				"ruff",
			},
		},
		ensure_installed = {
			-- Docker
			"hadolint",
			-- "vale",  # Not tested yet
			-- JSON
			"jsonlint",
			"jq",
			-- Python
			"debugpy",
			-- Rust
			"codelldb",
			-- Shell
			"shellcheck",
			"shfmt",
			-- YAML
			"actionlint",
			"yamllint",
			"yamlfmt",
			-- Zsh
			"beautysh",
		},
		handlers = {
			markdownlint = function() end,
			shfmt = function() end,
			sql_formatter = function() end,
			sqruff = function() end,
			stylelint = function() end,
			stylua = function() end,
		},
	})
end)
