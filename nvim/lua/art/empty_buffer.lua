-- Desenha a art atual (lua/art) em qualquer janela que esteja mostrando um buffer vazio sem
-- nome (o painel que sobra quando o nvim abre um diretorio, por exemplo).
local art = require("art")

local M = {}

local namespace = vim.api.nvim_create_namespace("art_empty_buffer")
local group = vim.api.nvim_create_augroup("ArtEmptyBuffer", { clear = true })

-- Enquanto a arte esta na tela a janela nao mostra numero de linha, sinal nem
-- dobra; os valores originais ficam guardados por janela para serem devolvidos
-- assim que o buffer deixar de estar vazio.
local HIDDEN = {
  number = false,
  relativenumber = false,
  signcolumn = "no",
  foldcolumn = "0",
  statuscolumn = "",
}

local saved = {}

local function hide_gutter(window)
  if saved[window] then
    return
  end
  local previous = {}
  for option, _ in pairs(HIDDEN) do
    previous[option] = vim.wo[window][option]
  end
  saved[window] = previous
  for option, value in pairs(HIDDEN) do
    vim.wo[window][option] = value
  end
end

local function restore_gutter(window)
  local previous = saved[window]
  if not previous then
    return
  end
  saved[window] = nil
  if not vim.api.nvim_win_is_valid(window) then
    return
  end
  for option, value in pairs(previous) do
    vim.wo[window][option] = value
  end
end

local function is_blank(buffer)
  if vim.bo[buffer].buftype ~= "" or vim.bo[buffer].modified then
    return false
  end
  if vim.api.nvim_buf_get_name(buffer) ~= "" then
    return false
  end
  if vim.api.nvim_buf_line_count(buffer) > 1 then
    return false
  end
  return vim.api.nvim_buf_get_lines(buffer, 0, 1, false)[1] == ""
end

local function draw(window)
  local buffer = vim.api.nvim_win_get_buf(window)
  vim.api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
  if not is_blank(buffer) then
    restore_gutter(window)
    return
  end

  hide_gutter(window)

  local ok, virt_lines = pcall(art.current().to_virt_lines, vim.api.nvim_win_get_width(window))
  if not ok then
    return
  end

  -- A unica linha real do buffer ja ocupa uma linha da tela, e virt_lines nao
  -- podem ser desenhadas acima dela: o resto do espaco vira padding em cima.
  local padding = math.floor((vim.api.nvim_win_get_height(window) - #virt_lines - 1) / 2)
  for _ = 1, math.max(0, padding) do
    table.insert(virt_lines, 1, { { "", "Normal" } })
  end

  pcall(vim.api.nvim_buf_set_extmark, buffer, namespace, 0, 0, { virt_lines = virt_lines })
end

local function refresh()
  for window, _ in pairs(saved) do
    if not vim.api.nvim_win_is_valid(window) then
      saved[window] = nil
    end
  end
  for _, window in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(window) and vim.api.nvim_win_get_config(window).relative == "" then
      pcall(draw, window)
    end
  end
end

function M.setup()
  art.define_highlights()
  art.on_change(function()
    vim.schedule(refresh)
  end)
  vim.api.nvim_create_autocmd({
    "BufWinEnter",
    "WinEnter",
    "WinClosed",
    "WinResized",
    "VimResized",
    "TextChanged",
    "TextChangedI",
    "ColorScheme",
  }, {
    group = group,
    callback = function()
      vim.schedule(refresh)
    end,
  })
  vim.schedule(refresh)
end

return M
