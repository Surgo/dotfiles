vim.schedule(function()
	require("mason").setup({})

	require("mason-lspconfig").setup({
		-- Python servers are gated by refresh_python_ls() in plugins/lspconfig.lua
		automatic_enable = { exclude = { "pylsp", "ruff" } },
		ensure_installed = {
			-- https://github.com/mason-org/mason-lspconfig.nvim?tab=readme-ov-file#available-lsp-servers
			-- All
			"copilot",
			"typos_lsp",
			-- CSS
			"stylelint_lsp",
			"tailwindcss",
			-- Docker
			"dockerls",
			"docker_compose_language_service",
			-- JSON
			"jsonls",
			-- Lua
			"lua_ls",
			"stylua",
			-- Markdown
			"rumdl",
			-- Python
			"pylsp",
			"ruff",
			-- Rust
			"rust_analyzer",
			-- Shell
			"bashls",
			-- SQL
			"sqruff",
			-- Terraform
			"terraformls",
			"tflint",
			-- HTML
			"html",
			-- TypeScript / JavaScript
			"astro",
			"ts_ls",
			"eslint",
		},
	})
end)
