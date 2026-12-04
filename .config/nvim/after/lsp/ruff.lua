local utils = require("utils")

-- pylsp always answers navigation; ruff starts only where the project has it
return {
	root_dir = function(bufnr, on_dir)
		if utils.has_tool_in_venv("ruff") then
			on_dir(vim.fs.root(bufnr, vim.lsp.config.ruff.root_markers))
		end
	end,
}
