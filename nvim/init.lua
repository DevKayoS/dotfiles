-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

vim.keymap.set("n", "<leader>/", function()
    require("telescope.builtin").live_grep({
        search_dirs = { vim.fn.getcwd() },
    })
end, { desc = "Search in current directory" })

-- Configurar Telescope para ignorar dist
local telescope = require("telescope")
telescope.setup({
    defaults = {
        file_ignore_patterns = { "dist", "node_modules", ".git" },
        vimgrep_arguments = {
            "rg",
            "--color=never",
            "--no-heading",
            "--with-filename",
            "--line-number",
            "--column",
            "--smart-case",
            "--glob=!dist/*",
            "--glob=!node_modules/*",
        },
    },
})
