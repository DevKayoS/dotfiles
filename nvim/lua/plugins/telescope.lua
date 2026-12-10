return {
    {
        "nvim-telescope/telescope.nvim",
        dependencies = {
            "nvim-lua/plenary.nvim",
        },
        opts = function(_, opts)
            -- Configuração para find_files (<leader><space>)
            opts.defaults = vim.tbl_deep_extend("force", opts.defaults or {}, {
                file_ignore_patterns = {
                    "node_modules/",
                    "%.git/",
                    "%.o$",
                    "%.a$",
                    "%.so$",
                    "%.dylib$",
                },
            })

            -- Usa fd para find_files, que respeita .gitignore automaticamente
            opts.pickers = opts.pickers or {}
            opts.pickers.find_files = {
                find_command = { "fd", "--type", "f", "--color", "never", "--strip-cwd-prefix" },
            }

            -- Configuração específica para live_grep (<leader>sg)
            opts.pickers = opts.pickers or {}
            opts.pickers.live_grep = {
                additional_args = function()
                    return {
                        "--hidden",
                        "--glob=!**/.dist/**",
                        "--glob=!**/dist/**",
                        "--glob=!**/node_modules/**",
                        "--glob=!**/.git/**",
                    }
                end,
            }

            return opts
        end,
        keys = {
            -- Opcional: Você pode criar um atalho customizado para testar
            {
                "<leader>sf",
                function()
                    require("telescope.builtin").find_files({
                        file_ignore_patterns = {
                            "^\\.dist/",
                            "^dist/",
                            "node_modules",
                            "\\.git",
                        },
                    })
                end,
                desc = "Find Files (ignoring dist)",
            },
        },
    },
}
