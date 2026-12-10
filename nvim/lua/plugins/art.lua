-- Art do dashboard do alpha (padrao: musashi; :Art troca). O painel vazio fica
-- em lua/art/empty_buffer.lua.
local art = require("art")

local function watch_colorscheme()
  art.define_highlights()
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("Art", { clear = false }),
    callback = art.define_highlights,
  })
end

local function render_header(header)
  local lines, highlights = art.current().to_alpha()
  header.val = lines
  header.opts.hl = highlights
end

return {
  -- dashboard-nvim brigava com o alpha pelo VimEnter
  { "nvimdev/dashboard-nvim", enabled = false },
  {
    "goolord/alpha-nvim",
    opts = function(_, dashboard)
      watch_colorscheme()

      local header = dashboard.section.header
      header.opts.position = "center"
      render_header(header)
      art.on_change(function()
        render_header(header)
        if vim.bo.filetype == "alpha" then
          vim.cmd("AlphaRedraw")
        end
      end)
      return dashboard
    end,
  },
}
