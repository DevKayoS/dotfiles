-- Renderiza as arts em braille de lua/art/pieces/ com um degrade de tinta,
-- claro em cima e apagando embaixo (Kanagawa Dragon).
local M = {}

local TOP, BOTTOM = { 0xc5, 0xc9, 0xc5 }, { 0x5c, 0x62, 0x6a }
local STEPS = 8

local function group(step)
  return "ArtInk" .. step
end

local function mix(step)
  local t = (step - 1) / (STEPS - 1)
  local channels = {}
  for i = 1, 3 do
    channels[i] = math.floor(TOP[i] + (BOTTOM[i] - TOP[i]) * t + 0.5)
  end
  return string.format("#%02x%02x%02x", channels[1], channels[2], channels[3])
end

function M.define_highlights()
  for step = 1, STEPS do
    vim.api.nvim_set_hl(0, group(step), { fg = mix(step) })
  end
end

local function group_for(row, total)
  return group(math.min(STEPS, math.floor((row - 1) / total * STEPS) + 1))
end

function M.to_alpha(piece)
  local highlights = {}
  for row, line in ipairs(piece) do
    highlights[row] = { { group_for(row, #piece), 0, #line } }
  end
  return vim.deepcopy(piece), highlights
end

function M.to_virt_lines(piece, window_width)
  local width = 0
  for _, line in ipairs(piece) do
    width = math.max(width, vim.fn.strdisplaywidth(line))
  end
  local padding = string.rep(" ", math.max(0, math.floor((window_width - width) / 2)))

  local virt_lines = {}
  for row, line in ipairs(piece) do
    virt_lines[row] = { { padding, "Normal" }, { line, group_for(row, #piece) } }
  end
  return virt_lines
end

return M
