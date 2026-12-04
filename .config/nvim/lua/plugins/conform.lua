local conform = require("conform")
local utils = require("utils")

local prettier = { "prettier" }
local ruff = function()
	return utils.get_tool_path("ruff")
end

conform.setup({
	formatters_by_ft = {
		astro = prettier,
		css = prettier,
		graphql = prettier,
		handlebars = prettier,
		html = prettier,
		javascript = prettier,
		javascriptreact = prettier,
		json = prettier,
		jsonc = prettier,
		less = prettier,
		python = function()
			if utils.has_tool_in_venv("ruff") then
				return { "ruff_fix", "ruff_format" }
			end
			return {}
		end,
		scss = prettier,
		svelte = prettier,
		typescript = prettier,
		typescriptreact = prettier,
		vue = prettier,
		yaml = { "yamlfmt" },
	},
	formatters = {
		ruff_fix = { command = ruff },
		ruff_format = { command = ruff },
	},
	default_format_opts = {
		lsp_format = "fallback",
	},
	format_on_save = function()
		if vim.g.format_on_save_enabled then
			return { timeout_ms = 3000 }
		end
	end,
})

vim.g.format_on_save_enabled = true

vim.api.nvim_create_user_command("ToggleFormatOnSave", function()
	vim.g.format_on_save_enabled = not vim.g.format_on_save_enabled
	vim.notify("Format on save " .. (vim.g.format_on_save_enabled and "ENABLED" or "DISABLED"))
end, {})

vim.api.nvim_create_user_command("Format", function()
	conform.format()
end, {})
