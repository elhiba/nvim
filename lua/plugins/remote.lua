-- ~/.config/nvim/lua/plugins/remote-nvim.lua
return {
  "amitds1997/remote-nvim.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-telescope/telescope.nvim",
  },
  config = function()
    require("remote-nvim").setup({
      providers = {
        devpod = {
          cli = {
            name = "devpod",
            args = {
              "up",
              ".", -- ← current directory as workspace
              "--log-output",
              "json",
              "--silent",
              "--ide",
              "none",
            },
          },
        },
      },
    })
  end,
}
