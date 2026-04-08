-- 1. BASIC SETTINGS
vim.opt.number = true -- show line numbers
vim.opt.relativenumber = true -- relative numbers for jumping
vim.opt.tabstop = 4 -- 4 spaces for a tab
vim.opt.shiftwidth = 4 
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.termguicolors = true -- better colors for the terminal


-- 2. PLUGIN MANAGER Lazy.nvim
-- self installs Lazy.nvim if missing
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({"git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath})
end
vim.opt.rtp:prepend(lazypath)
--
require("lazy").setup({
	-- -- SYNTAX: fast, smart highlighting
	{"nvim-treesitter/nvim-treesitter", build = ":TSUpdate"},
	-- LSP: talks to clangd
	{"neovim/nvim-lspconfig"},
	
	
	-- COMPLETION: code suggestions
	{"hrsh7th/nvim-cmp", dependencies = {hrsh7th/cmp-nvim-lsp}},

	-- debugging: nvim-dap
	{ "mfussenegger/nvim-dap" },
	{ "rcarriga/nvim-dap-ui", dependencies = {"mfussenegger/nvim-dap", "nvim-neotest/nvim-nio"}},
})

-- 3. C dev setup LSP
local lspconfig = require('lspconfig')
-- assumes clanged is installed 
lspconfig.clangd.setup({
	capabilities = require('cmp_nvim_lsp').default_capabilities(),
})

-- 4. Makefile integration
--
vim.keymap.set('n', '<F5>', ':make<CR>', {desc = "Run Makefile"})


-- 5. debugger
local dap = require('dap')
dap.adapters.gdb = {
	type = "executable",
	command = "gdb"
	args = { "-i", "dap"}
}
dap.configuration.c = {
	{
		name = "Launch",
		type = "gdb",
		request = "launch",
		program = function()
			return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
		end,
		cwd = "${workspaceFolder}",
		stopAtBeginningOfMainSubprogram = false,
	},
}


-- UI for debugger
require("dapui").setup()
vim.keymap.set('n', '<leader>db', dap.toggle_breakpoint)
vim.keymap.set('n', '<leader>dc', dap.continue)
vim.keymap.set('n', '<leader>du', require("dapui").toggle)
