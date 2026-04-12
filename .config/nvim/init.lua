-- 0. SET LEADER KEY (must be before lazy)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- 1. BOOTSTRAP LAZY.NVIM
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath
  })
end
vim.opt.rtp:prepend(lazypath)

-- 2. PLUGINS
require("lazy").setup({
  -- TREESITTER (pinned to master + correct module for your Neovim 0.10)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.config").setup({   -- singular "config" as you discovered
        ensure_installed = { "c", "cpp", "lua", "vim", "vimdoc" },
        highlight = { enable = true },
        incremental_selection = { enable = true },
      })
    end,
  },

  -- LSP + Completion
  {
    "neovim/nvim-lspconfig",
    version = "v1.*",        -- avoids the deprecation warning on 0.10
    lazy = false,
    dependencies = { "hrsh7th/cmp-nvim-lsp" },
    config = function()
      local lspconfig = require("lspconfig")
      lspconfig.clangd.setup({
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
      })
    end,
  },

  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = { "hrsh7th/cmp-nvim-lsp" },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        mapping = cmp.mapping.preset.insert({
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping.select_next_item(),
        }),
        sources = { { name = "nvim_lsp" } },
      })
    end,
  },

  -- Debugging
  { "mfussenegger/nvim-dap", lazy = false },
  {
    "rcarriga/nvim-dap-ui",
    lazy = false,
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      dapui.setup()

      dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end
    end,
  },
})


-- 3. DAP CONFIG FOR C/C++ (improved for reliable breakpoints)
local dap = require("dap")

dap.adapters.gdb = {
  type = "executable",
  command = "gdb",
  args = { "-i", "dap" },
}

dap.configurations.c = {
  {
    name = "Launch",
    type = "gdb",
    request = "launch",
    program = "./program",                    -- no more typing every time
    cwd = "${workspaceFolder}",
    stopAtBeginningOfMainSubprogram = true,   -- changed to true so it stops at main
  },
}



-- 4. BASIC SETTINGS & KEYMAPS
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.keymap.set("n", "<F5>", ":make<CR>", { desc = "Build" })
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint)
vim.keymap.set("n", "<leader>dr", dap.continue)
-- Add these useful debugging keymaps
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle Breakpoint" })
vim.keymap.set("n", "<leader>dr", dap.continue,          { desc = "Run / Continue" })
vim.keymap.set("n", "<F10>",      dap.step_over,         { desc = "Step Over" })
vim.keymap.set("n", "<F11>",      dap.step_into,         { desc = "Step Into" })
vim.keymap.set("n", "<F12>",      dap.step_out,          { desc = "Step Out" })


