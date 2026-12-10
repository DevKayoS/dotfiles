-- ~/.config/nvim/lua/config/telescope.lua
return function(opts)
    opts.defaults = opts.defaults or {}
    opts.defaults.file_ignore_patterns = opts.defaults.file_ignore_patterns or {}

    -- Adiciona os padrões para ignorar
    vim.list_extend(opts.defaults.file_ignore_patterns, {
        "dist",
        "node_modules",
        ".git",
        ".next",
    })

    opts.defaults.vimgrep_arguments = {
        "rg",
        "--color=never",
        "--no-heading",
        "--with-filename",
        "--line-number",
        "--column",
        "--smart-case",
        "--glob=!dist/*",
        "--glob=!node_modules/*",
    }

    return opts
end
