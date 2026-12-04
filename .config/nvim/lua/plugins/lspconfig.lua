local lsp_log_max_size = 10 * 1024 * 1024
local lsp_log_stat = vim.uv.fs_stat(vim.lsp.log.get_filename())
if lsp_log_stat and lsp_log_stat.size > lsp_log_max_size then
	vim.uv.fs_unlink(vim.lsp.log.get_filename())
end

local completion_kind_hl = {
	Class = "@type",
	Constant = "@constant",
	Constructor = "@constructor",
	Enum = "@type",
	EnumMember = "@constant",
	Field = "@variable.member",
	File = "@string.special.path",
	Folder = "@string.special.path",
	Function = "@function",
	Interface = "@type",
	Keyword = "@keyword",
	Method = "@function.method",
	Module = "@module",
	Property = "@property",
	Snippet = "@keyword",
	Struct = "@type",
	Text = "@string",
	Variable = "@variable",
}

local setup_user_lsp_config = function(event)
	-- Buffer local mappings.
	-- See `:help vim.lsp.*` for documentation on any of the below functions
	local map = function(keys, func, desc)
		vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
	end
	-- Jump to the definition of the word under your cursor.
	--  This is where a variable was first declared, or where a function is defined, etc.
	--  To jump back, press <C-t>.
	map("gd", require("telescope.builtin").lsp_definitions, "[G]oto [D]efinition")

	-- Find references for the word under your cursor.
	map("grr", require("telescope.builtin").lsp_references, "[G]oto [R]eferences")

	-- Jump to the implementation of the word under your cursor.
	--  Useful when your language has ways of declaring types without an actual implementation.
	map("gI", require("telescope.builtin").lsp_implementations, "[G]oto [I]mplementation")

	-- Jump to the type of the word under your cursor.
	--  Useful when you're not sure what type a variable is and you want to see
	--  the definition of its *type*, not where it was *defined*.
	map("<leader>D", require("telescope.builtin").lsp_type_definitions, "Type [D]efinition")

	-- Fuzzy find all the symbols in your current document.
	--  Symbols are things like variables, functions, types, etc.
	map("<leader>ds", require("telescope.builtin").lsp_document_symbols, "[D]ocument [S]ymbols")

	-- Fuzzy find all the symbols in your current workspace.
	--  Similar to document symbols, except searches over your entire project.
	map("<leader>ws", require("telescope.builtin").lsp_dynamic_workspace_symbols, "[W]orkspace [S]ymbols")

	-- WARN: This is not Goto Definition, this is Goto Declaration.
	--  For example, in C this would take you to the header.
	map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")

	-- The following two autocommands are used to highlight references of the
	-- word under your cursor when your cursor rests there for a little while.
	--    See `:help CursorHold` for information about when this is executed
	--
	-- When you move your cursor, the highlights will be cleared (the second autocommand).
	local client = vim.lsp.get_client_by_id(event.data.client_id)
	if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_completion) then
		vim.lsp.completion.enable(true, client.id, event.buf, {
			autotrigger = true,
			convert = function(item)
				local kind = vim.lsp.protocol.CompletionItemKind[item.kind]
				return { kind_hlgroup = kind and completion_kind_hl[kind] or nil }
			end,
		})
	end

	if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlineCompletion, event.buf) then
		vim.lsp.inline_completion.enable(true, { bufnr = event.buf })

		local imap = function(keys, func, desc)
			vim.keymap.set("i", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
		end
		imap("<M-l>", vim.lsp.inline_completion.get, "Accept inline completion")
		vim.keymap.set("i", "<Tab>", function()
			if vim.snippet.active({ direction = 1 }) then
				return "<Cmd>lua vim.snippet.jump(1)<CR>"
			end
			if vim.lsp.inline_completion.get() then
				return ""
			end
			return "<Tab>"
		end, { buffer = event.buf, expr = true, desc = "LSP: Accept inline completion" })
		imap("<M-]>", function()
			vim.lsp.inline_completion.select({ count = 1 })
		end, "Next inline completion")
		imap("<M-[>", function()
			vim.lsp.inline_completion.select({ count = -1 })
		end, "Previous inline completion")
	end

	if client and client.server_capabilities.documentHighlightProvider then
		vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
			buffer = event.buf,
			callback = function()
				for _, c in ipairs(vim.lsp.get_clients({ bufnr = event.buf })) do
					if
						c.server_capabilities.documentHighlightProvider
						and c:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight)
					then
						vim.lsp.buf.document_highlight()
						return
					end
				end
			end,
		})

		vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
			buffer = event.buf,
			callback = vim.lsp.buf.clear_references,
		})
	end
end

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.general = capabilities.general or {}
capabilities.general.positionEncodings = { "utf-16" }
vim.lsp.config("*", { capabilities = capabilities })

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLspConfig", {}),
	callback = setup_user_lsp_config,
})
