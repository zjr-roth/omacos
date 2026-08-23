-- omacos — keep Neovim on the active theme.
--
-- Installed to ~/.config/nvim/lua/plugins/omacos-theme.lua. It resolves the
-- current-theme symlink at startup and returns whatever plugin spec that theme
-- ships, so `omacos theme set` needs to know nothing about Neovim.
--
-- Themes with a first-party colorscheme (tokyonight.nvim, kanagawa.nvim, ...)
-- return that. The rest return aether.nvim fed with the theme's palette.
--
-- Colorschemes are resolved when lazy.nvim builds its spec, so a theme change
-- lands on the next `nvim`, not the running one.

local uv = vim.uv or vim.loop
local path = vim.fn.expand("~/.config/omacos/current-theme/neovim.lua")

if not uv.fs_stat(path) then
  return {}
end

local ok, spec = pcall(dofile, path)
if not ok then
  vim.notify("omacos: could not load theme colorscheme\n" .. tostring(spec), vim.log.levels.WARN)
  return {}
end

return type(spec) == "table" and spec or {}
