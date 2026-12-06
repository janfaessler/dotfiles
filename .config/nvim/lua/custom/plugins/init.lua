-- Loads every other .lua file in this folder (order unspecified).
local dir = vim.fn.stdpath('config') .. '/lua/custom/plugins'
for _, f in ipairs(vim.fn.readdir(dir, [[v:val =~ '\.lua$' && v:val !=# 'init.lua']])) do
  require('custom.plugins.' .. (f:gsub('%.lua$', '')))
end
