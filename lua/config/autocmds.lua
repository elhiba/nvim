-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
--
-- Enhanced "jump to definition" functionality with F12/Alt+G
-- This version works even without LSP by using Vim's built-in tag system as fallback
local function setup_definition_jumps()
  -- Create a user command group for our commands
  local user_cmd_group = vim.api.nvim_create_augroup("UserDefinitionCommands", { clear = true })

  -- Function to jump to definition with fallbacks
  local function smart_jump_to_definition()
    -- First try: LSP-based definition
    local has_lsp = false
    for _, client in pairs(vim.lsp.get_active_clients({ bufnr = 0 })) do
      if client.server_capabilities.definitionProvider then
        has_lsp = true
        vim.lsp.buf.definition()
        return
      end
    end

    -- Second try: Tag-based definition for non-LSP files
    if not has_lsp then
      -- Check if tags file exists
      if vim.fn.filereadable("tags") == 1 or vim.fn.filereadable("TAGS") == 1 then
        vim.cmd("tag " .. vim.fn.expand("<cword>"))
        return
      end

      -- Third try: grep-based search as last resort (find declarations/definitions in project)
      local word = vim.fn.expand("<cword>")
      if word and word ~= "" then
        -- Use ripgrep if available, otherwise fall back to grep
        local grep_cmd = ""
        if vim.fn.executable("rg") == 1 then
          grep_cmd = "silent grep! -r 'function.*"
            .. word
            .. "\\|"
            .. word
            .. "\\s*=\\s*function\\|class.*"
            .. word
            .. "' ."
        else
          grep_cmd = "silent grep! -r 'function.*"
            .. word
            .. "\\|"
            .. word
            .. "\\s*=\\s*function\\|class.*"
            .. word
            .. "' ."
        end

        vim.cmd(grep_cmd)
        vim.cmd("copen")
        vim.notify("LSP not available. Using grep to find '" .. word .. "'", vim.log.levels.INFO)
        return
      end
    end

    -- If nothing worked
    vim.notify("No definition found. Try generating tags with 'ctags -R .'", vim.log.levels.WARN)
  end

  -- Setup keymaps for normal mode
  vim.keymap.set("n", "<F12>", function()
    smart_jump_to_definition()
  end, { desc = "Smart go to definition (F12)" })

  vim.keymap.set("n", "<M-g>", function()
    smart_jump_to_definition()
  end, { desc = "Smart go to definition (Alt+G)" })

  -- Setup keymaps for insert mode
  vim.keymap.set("i", "<F12>", function()
    -- Exit insert mode
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
    -- Call definition function
    smart_jump_to_definition()
  end, { desc = "Smart go to definition from insert mode (F12)" })

  vim.keymap.set("i", "<M-g>", function()
    -- Exit insert mode
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
    -- Call definition function
    smart_jump_to_definition()
  end, { desc = "Smart go to definition from insert mode (Alt+G)" })

  -- Add gd as well (common Vim keybinding for "goto definition")
  vim.keymap.set("n", "gd", function()
    smart_jump_to_definition()
  end, { desc = "Smart go to definition (gd)" })

  -- Create a command to generate tags
  vim.api.nvim_create_user_command("GenerateTags", function()
    if vim.fn.executable("ctags") == 1 then
      vim.cmd("!ctags -R .")
      vim.notify("Tags generated successfully", vim.log.levels.INFO)
    else
      vim.notify("ctags not found. Please install it for better code navigation", vim.log.levels.ERROR)
    end
  end, { desc = "Generate tags file for code navigation" })
end

-- Call the setup function
setup_definition_jumps()
