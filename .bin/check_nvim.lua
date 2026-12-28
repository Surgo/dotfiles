local install = vim.env.DOTFILES_INSTALL == "1"
local timeout = 600000
assert(vim.v.errmsg == "", vim.v.errmsg)
assert(package.loaded["plugins.octo"] and vim.g.colors_name, "Incomplete Neovim startup")
assert(require("telescope").extensions.fzf, "Missing telescope-fzf-native")

for _, pattern in ipairs({ "init.lua", "lua/**/*.lua", "after/**/*.lua" }) do
	for _, file in ipairs(vim.fn.globpath(vim.fn.stdpath("config"), pattern, false, true)) do
		assert(loadfile(file))
	end
end

local languages = require("plugins.treesitter")
local config = require("nvim-treesitter.config")
local parsers = require("nvim-treesitter.parsers")
if install then
	assert(require("nvim-treesitter").install(vim.deepcopy(languages)):wait(timeout), "Tree-sitter install failed")
end
local count = 0
for _, name in ipairs(config.norm_languages(vim.deepcopy(languages))) do
	if parsers[name].install_info then
		local path = vim.fn.stdpath("data") .. "/site/parser/" .. name .. ".so"
		assert(vim.treesitter.language.add(name, { path = path }), "Missing parser: " .. name)
		count = count + 1
	end
end
print("Tree-sitter parsers loaded: " .. count)

-- mason-lspconfig schedules setup and skips automatic installs in headless mode.
assert(vim.wait(10000, function()
	return require("mason").has_setup
end), "Mason setup timed out")
local registry = require("mason-registry")
if install then
	assert(registry.refresh(), "Unable to refresh Mason registry")
end
local mappings = require("mason-lspconfig.mappings").get_mason_map()
-- Multiple packages can provide the same server (for example, stylelint_lsp).
local providers = mappings.lspconfig_to_package
for _, name in ipairs(registry.get_installed_package_names()) do
	local server = mappings.package_to_lspconfig[name]
	if server then
		providers[server] = name
	end
end
local names = vim.deepcopy(require("plugins.mason-tool-installer"))
for _, server in ipairs(require("mason-lspconfig.settings").current.ensure_installed) do
	names[#names + 1] = assert(providers[server], "Unknown LSP server: " .. server)
end

local pending = 0
local started = false
local missing = {}
for _, name in ipairs(names) do
	local pkg = registry.get_package(name)
	if not pkg:is_installed() then
		if install then
			started = true
			pending = pending + 1
			pkg:install({}, function(ok)
				if not ok then
					table.insert(missing, name)
				end
				pending = pending - 1
			end)
		else
			table.insert(missing, name)
		end
	end
end
assert(vim.wait(timeout, function()
	return pending == 0
end), "Mason install timed out")
assert(#missing == 0, "Missing Mason packages: " .. table.concat(missing, ", "))
print("Mason packages installed: " .. #names)
-- A macOS child process can close its pipe before Mason shuts down stdin.
-- Only retry after all installers succeeded. Recheck in a fresh process.
if started and vim.v.errmsg:find("ENOTCONN", 1, true) and vim.v.errmsg:find("mason-core/async/", 1, true) then
	print(vim.v.errmsg)
	vim.cmd("noautocmd cquit 75")
end
assert(vim.v.errmsg == "", vim.v.errmsg)
