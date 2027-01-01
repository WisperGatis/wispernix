-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Palette Matugen (Hyprland) : appliquée ici, une fois les plugins chargés (VeryLazy).
-- Les erreurs sont affichées au lieu de retomber silencieusement sur le thème par défaut.
do
  -- Session Hyprland : palette écrite par Matugen (chemin propre). Sinon : palette de Noctalia.
  local in_hyprland = vim.env.HYPRLAND_INSTANCE_SIGNATURE ~= nil
    or (vim.env.XDG_CURRENT_DESKTOP or ""):find("Hyprland") ~= nil
  local path = vim.fn.expand(in_hyprland and "~/.cache/wispernix/nvim/matugen.lua" or "~/.cache/noctalia/nvim/matugen.lua")
  -- vim.schedule : on passe après le colorscheme par défaut de LazyVim, sinon il l'écrase.
  vim.schedule(function()
    local ok, theme = pcall(dofile, path)
    if not ok then
      vim.notify("matugen.lua : " .. tostring(theme), vim.log.levels.WARN)
    elseif type(theme) == "table" and theme.setup then
      local ok_setup, err = pcall(theme.setup)
      if not ok_setup then
        vim.notify("matugen setup : " .. tostring(err), vim.log.levels.WARN)
      end
    end
  end)
end
