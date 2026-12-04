-- https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#lua_ls
return {
	on_init = function(client)
		if client.workspace_folders then
			local path = client.workspace_folders[1].name
			if
				path ~= vim.fn.stdpath("config")
				and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
			then
				return
			end
		end

		client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
			runtime = {
				version = "LuaJIT",
				path = {
					"lua/?.lua",
					"lua/?/init.lua",
				},
			},
			workspace = {
				library = {
					vim.env.VIMRUNTIME,
					"${3rd}/luv/library",
					"${3rd}/busted/library",
				},
				ignoreDir = {
					"pack/plugins/start",
					"pack/colorscheme/start",
				},
				checkThirdParty = "Disable",
			},
		})
	end,
	settings = {
		Lua = {
			format = { enable = false },
		},
	},
}
