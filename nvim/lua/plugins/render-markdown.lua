return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      anti_conceal = { enabled = false }, -- linha do cursor continua renderizada
      render_modes = { "n", "c", "t" }, -- no insert mostra cru pra editar
    },
  },
  {
    -- sem markdownlint: os avisos de estilo poluem a leitura
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        markdown = {},
        ["markdown.mdx"] = {},
      },
    },
  },
  {
    -- none-ls também roda markdownlint-cli2; tira daqui também
    "nvimtools/none-ls.nvim",
    optional = true,
    opts = function(_, opts)
      local md = require("null-ls").builtins.diagnostics.markdownlint_cli2
      opts.sources = vim.tbl_filter(function(src)
        return src ~= md
      end, opts.sources or {})
    end,
  },
}
