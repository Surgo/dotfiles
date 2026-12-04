local lint = require("lint")
local utils = require("utils")

lint.linters_by_ft = {
	dockerfile = { "hadolint" },
	python = { "mypy" },
	yaml = { "yamllint" },
}

lint.linters.mypy.cmd = utils.get_tool_path("mypy")
vim.list_extend(lint.linters.mypy.args, { "--python-executable", utils.get_python_exec_path() })

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
	desc = "Run linters",
	group = vim.api.nvim_create_augroup("Lint", { clear = true }),
	callback = function(event)
		-- mason adds its bin to PATH in a scheduled setup
		vim.schedule(function()
			if not vim.api.nvim_buf_is_valid(event.buf) then
				return
			end
			vim.api.nvim_buf_call(event.buf, function()
				lint.try_lint()
				if vim.api.nvim_buf_get_name(event.buf):find("/%.github/workflows/") then
					lint.try_lint("actionlint")
				end
			end)
		end)
	end,
})
