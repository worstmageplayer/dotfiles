local user_group = vim.api.nvim_create_augroup("user-autocmds", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = user_group,
  callback = function()
    vim.hl.on_yank { timeout = 50 }
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = user_group,
  pattern = "*",
  callback = function()
    local save = vim.fn.winsaveview()
    vim.cmd([[%s/\s\+$//e]])
    vim.fn.winrestview(save)
  end,
})
