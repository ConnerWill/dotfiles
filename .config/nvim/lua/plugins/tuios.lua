-- ~/.config/nvim/lua/plugins/tuios.lua
-- Plugin: https://github.com/Tim4c/tuios-nvim-navigator

-- Only load if tuios is installed
if vim.fn.executable("tuios") == 0 then
  return {}
end

return {
  {
    "Tim4c/tuios-nvim-navigator",
    config = function()
      require("tuios-nvim-navigator").setup()
    end,
  }
}
