-- Escolhe qual art aparece no dashboard e no painel vazio. Troca com :Art <nome>
-- (sem nome sorteia); o padrao vem de vim.g.art.
local braille = require("art.braille")
local gengar = require("gengar")
local sprites = require("gengar.sprites")

local M = {}

local GENGAR_AURA = { aura_inner = 2, aura_outer = 4 }
local DEFAULT = "musashi"

local renderers = {
  gengar = {
    to_alpha = function()
      return gengar.to_alpha(sprites.full, GENGAR_AURA)
    end,
    to_virt_lines = function(width)
      return gengar.to_virt_lines(sprites.full, width, GENGAR_AURA)
    end,
  },
}

-- Cada arquivo em lua/art/pieces/ vira uma art (gere com scripts/img2braille.py).
local pieces_dir = vim.fn.stdpath("config") .. "/lua/art/pieces"
for file in vim.fs.dir(pieces_dir) do
  local name = file:match("^(.+)%.lua$")
  if name then
    local piece = require("art.pieces." .. name)
    renderers[name] = {
      to_alpha = function()
        return braille.to_alpha(piece)
      end,
      to_virt_lines = function(width)
        return braille.to_virt_lines(piece, width)
      end,
    }
  end
end

function M.names()
  local names = vim.tbl_keys(renderers)
  table.sort(names)
  return names
end

function M.current()
  local name = vim.g.art or DEFAULT
  return renderers[name] or renderers[DEFAULT]
end

function M.define_highlights()
  gengar.define_highlights()
  braille.define_highlights()
end

local listeners = {}

function M.on_change(callback)
  listeners[#listeners + 1] = callback
end

local function random_other()
  local others = vim.tbl_filter(function(name)
    return name ~= (vim.g.art or DEFAULT)
  end, M.names())
  return others[math.random(#others)]
end

function M.select(name)
  local chosen = name ~= "" and name or random_other()
  if not renderers[chosen] then
    vim.notify("Art desconhecida: " .. chosen .. " (tem: " .. table.concat(M.names(), ", ") .. ")", vim.log.levels.WARN)
    return
  end
  vim.g.art = chosen
  for _, callback in ipairs(listeners) do
    callback()
  end
end

vim.api.nvim_create_user_command("Art", function(command)
  M.select(command.args)
end, { nargs = "?", complete = M.names, desc = "Troca a art do dashboard" })

return M
