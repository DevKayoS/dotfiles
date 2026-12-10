-- Renderiza sprites de pixel art como meio-blocos (dois pixels por celula do
-- terminal), com uma cor de highlight por pixel.
local M = {}

local UPPER, LOWER = "▀", "▄"

M.palette = {
  ["#"] = "#231733", -- contorno
  ["P"] = "#7d55b5", -- roxo principal
  ["D"] = "#553a80", -- sombra
  ["W"] = "#f4f0fa", -- dentes
  ["R"] = "#ff5555", -- olhos
  ["A"] = "#3d2a5c", -- aura interna
  ["B"] = "#2a1c3f", -- aura externa
}

local function hl_name(fg, bg)
  return "Gengar" .. fg:sub(2) .. (bg and ("x" .. bg:sub(2)) or "")
end

-- Um grupo por combinacao (fg, bg) possivel da paleta. Precisa rodar de novo a
-- cada troca de colorscheme, senao os grupos somem.
function M.define_highlights()
  local seen = {}
  for _, fg in pairs(M.palette) do
    for _, bg in pairs(M.palette) do
      local name = hl_name(fg, bg)
      if not seen[name] then
        seen[name] = true
        vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg })
      end
    end
    local solo = hl_name(fg, nil)
    if not seen[solo] then
      seen[solo] = true
      vim.api.nvim_set_hl(0, solo, { fg = fg })
    end
  end
end

-- Envolve o sprite numa aura: cada pixel vazio vira A ou B conforme a distancia
-- euclidiana ate o pixel opaco mais proximo (halo arredondado).
function M.with_aura(src, inner, outer)
  if outer <= 0 then
    return src
  end

  local src_w, src_h = #src[1], #src
  local width, height = src_w + outer * 2, src_h + outer * 2
  if height % 2 == 1 then
    height = height + 1
  end

  local function pixel_at(x, y)
    local row = src[y - outer]
    if not row then
      return "."
    end
    local col = x - outer
    if col < 1 or col > src_w then
      return "."
    end
    return row:sub(col, col)
  end

  local function distance_to_sprite(x, y)
    local nearest = math.huge
    for dy = -outer, outer do
      for dx = -outer, outer do
        if pixel_at(x + dx, y + dy) ~= "." then
          nearest = math.min(nearest, dx * dx + dy * dy)
        end
      end
    end
    return math.sqrt(nearest)
  end

  local grid = {}
  for y = 1, height do
    local row = {}
    for x = 1, width do
      local char = pixel_at(x, y)
      if char == "." then
        local distance = distance_to_sprite(x, y)
        if distance <= inner then
          char = "A"
        elseif distance <= outer then
          char = "B"
        end
      end
      row[#row + 1] = char
    end
    grid[#grid + 1] = table.concat(row)
  end
  return grid
end

-- Colapsa duas linhas de pixels numa linha de texto, devolvendo os pedacos
-- {texto, grupo} ja agrupados por cor.
local function collapse(top, bottom, width)
  local chunks = {}
  for i = 1, width do
    local fg = M.palette[top:sub(i, i)]
    local bg = M.palette[bottom:sub(i, i)]
    local char, group
    if fg then
      char, group = UPPER, hl_name(fg, bg)
    elseif bg then
      char, group = LOWER, hl_name(bg, nil)
    else
      char, group = " ", nil
    end

    local previous = chunks[#chunks]
    if previous and previous[2] == group then
      previous[1] = previous[1] .. char
    else
      chunks[#chunks + 1] = { char, group }
    end
  end
  return chunks
end

-- opts: { aura_inner = 2, aura_outer = 4 }
function M.to_chunks(sprite, opts)
  opts = opts or {}
  local canvas = M.with_aura(sprite, opts.aura_inner or 2, opts.aura_outer or 4)
  local width = #canvas[1]
  local blank = string.rep(".", width)

  local rows = {}
  for row = 1, #canvas, 2 do
    rows[#rows + 1] = collapse(canvas[row], canvas[row + 1] or blank, width)
  end
  return rows, width
end

-- Formato do alpha-nvim: lista de linhas + lista de ranges de highlight por
-- linha (as colunas sao offsets em bytes, e cada meio-bloco ocupa 3).
function M.to_alpha(sprite, opts)
  local rows = M.to_chunks(sprite, opts)
  local lines, highlights = {}, {}

  for _, chunks in ipairs(rows) do
    local pieces, line_hl, col = {}, {}, 0
    for _, chunk in ipairs(chunks) do
      local text, group = chunk[1], chunk[2]
      pieces[#pieces + 1] = text
      if group then
        line_hl[#line_hl + 1] = { group, col, col + #text }
      end
      col = col + #text
    end
    lines[#lines + 1] = table.concat(pieces)
    highlights[#highlights + 1] = line_hl
  end
  return lines, highlights
end

-- Formato de virt_lines de extmark, centralizado em `window_width`.
function M.to_virt_lines(sprite, window_width, opts)
  local rows, width = M.to_chunks(sprite, opts)
  local indent = math.max(0, math.floor((window_width - width) / 2))
  local padding = string.rep(" ", indent)

  local virt_lines = {}
  for _, chunks in ipairs(rows) do
    local line = { { padding, "Normal" } }
    for _, chunk in ipairs(chunks) do
      line[#line + 1] = { chunk[1], chunk[2] or "Normal" }
    end
    virt_lines[#virt_lines + 1] = line
  end
  return virt_lines
end

return M
