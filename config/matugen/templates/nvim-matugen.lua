-- Généré par Matugen (thème Hyprland) : palette base16 pour Neovim.
-- Chargé par config/nvim/lua/config/lazy.lua (~/.cache/noctalia/nvim/matugen.lua), via le plugin base16-nvim.
local M = {}

function M.setup()
  -- Clair ou sombre selon la luminosité du fond : Neovim doit suivre la palette, pas rester en sombre.
  local bg = "{{colors.surface.default.hex}}"
  local r = tonumber(bg:sub(2, 3), 16)
  local g = tonumber(bg:sub(4, 5), 16)
  local b = tonumber(bg:sub(6, 7), 16)
  vim.o.background = (0.299 * r + 0.587 * g + 0.114 * b) > 128 and "light" or "dark"

  require("base16-colorscheme").setup({
    base00 = "{{colors.surface.default.hex}}",
    base01 = "{{colors.surface_container_low.default.hex}}",
    base02 = "{{colors.surface_container_high.default.hex}}",
    base03 = "{{colors.outline.default.hex}}",
    base04 = "{{colors.on_surface_variant.default.hex}}",
    base05 = "{{colors.on_surface.default.hex}}",
    base06 = "{{colors.on_surface.default.hex}}",
    base07 = "{{colors.inverse_on_surface.default.hex}}",
    base08 = "{{colors.error.default.hex}}",
    base09 = "{{colors.tertiary.default.hex}}",
    -- Mêmes rôles que les ANSI de WezTerm (config/wezterm/colors/noctalia.lua).
    base0A = "{{colors.secondary.default.hex}}",
    base0B = "{{colors.tertiary.default.hex}}",
    base0C = "{{colors.on_secondary_container.default.hex}}",
    base0D = "{{colors.primary.default.hex}}",
    base0E = "{{colors.on_primary_container.default.hex}}",
    base0F = "{{colors.on_error_container.default.hex}}",
  })
end

return M
