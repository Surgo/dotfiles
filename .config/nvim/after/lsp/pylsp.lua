local utils = require("utils")

-- ruff supersedes pylsp's linters and formatters where the project provides it
local pylsp_settings = function()
	local has_autopep8 = utils.has_tool_in_venv("autopep8")
	local has_black = utils.has_tool_in_venv("black")
	local has_isort = utils.has_tool_in_venv("isort")
	local has_yapf = utils.has_tool_in_venv("yapf")
	local has_ruff = utils.has_tool_in_venv("ruff")
	local has_mypy = utils.has_tool_in_venv("mypy")
	local has_pylint = utils.has_tool_in_venv("pylint")

	return {
		pylsp = {
			plugins = {
				-- Formatters: only enable one
				autopep8 = { enabled = not has_ruff and has_autopep8 and not has_black and not has_yapf },
				black = { enabled = not has_ruff and has_black },
				yapf = { enabled = not has_ruff and has_yapf and not has_black },
				isort = { enabled = not has_ruff and has_isort },
				-- Linters: only enable one
				pyflakes = { enabled = not has_ruff and not has_mypy },
				pycodestyle = { enabled = not has_ruff and not has_black and not has_yapf and not has_autopep8 },
				mccabe = { enabled = false },
				pylint = { enabled = not has_ruff and has_pylint },
			},
		},
	}
end

return {
	on_init = function(client)
		client.config.settings = pylsp_settings()
		client:notify("workspace/didChangeConfiguration", {
			settings = client.config.settings,
		})
	end,
}
