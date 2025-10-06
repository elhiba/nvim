return {
  "Diogo-ss/42-C-Formatter.nvim",
  cmd = "CFormat42",
  config = function()
    local formatter = require "42-formatter"
    formatter.setup({
      formatter = "python3 -m c_formatter_42",
      filetypes = { c = true, h = true, cpp = true, hpp = true },
    })
    -- single line to map <F2> → :CFormat42 in C/C++ buffers
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "c", "h", "cpp", "hpp" },
      callback = function()
        vim.keymap.set("n", "<F2>", "<cmd>CFormat42<CR>", { buffer = true, desc = "Format with 42‑norm" })
      end,
    })
  end,
}

