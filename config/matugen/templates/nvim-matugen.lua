-- Généré par Matugen (thème Hyprland) : palette base16 pour Neovim.
-- Chargé par config/nvim/lua/config/lazy.lua (~/.cache/noctalia/nvim/matugen.lua), via le plugin base16-nvim.
local M = {}

function M.setup()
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
    base0A = "{{colors.tertiary.default.hex}}",
    base0B = "{{colors.secondary.default.hex}}",
    base0C = "{{colors.primary_container.default.hex}}",
    base0D = "{{colors.primary.default.hex}}",
    base0E = "{{colors.secondary_container.default.hex}}",
    base0F = "{{colors.on_error_container.default.hex}}",
  })
end

return M
