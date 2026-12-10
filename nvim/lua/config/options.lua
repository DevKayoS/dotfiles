-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Performance no WSL
vim.o.updatetime = 300 -- reduz delay do CursorHold (padrão 4000ms é lento)
vim.o.timeoutlen = 500 -- reduz tempo de espera de keymaps
vim.o.lazyredraw = false -- não usar lazyredraw com noice.nvim
vim.o.ttyfast = true -- indica terminal rápido
vim.o.synmaxcol = 200 -- não faz syntax highlight em linhas gigantes

-- Usar espaços ao invés de tabs
vim.o.expandtab = true

-- Quantidade de espaços por tab
vim.o.tabstop = 4 -- largura da tabulação
vim.o.softtabstop = 4 -- largura do tab enquanto digita
vim.o.shiftwidth = 4 -- largura do auto-indent

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "javascript", "typescript" },
    callback = function()
        vim.bo.expandtab = true
        vim.bo.shiftwidth = 4
        vim.bo.softtabstop = 4
    end,
})
