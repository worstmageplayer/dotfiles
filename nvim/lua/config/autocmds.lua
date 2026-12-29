local user_group = vim.api.nvim_create_augroup("user-autocmds", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = user_group,
  callback = function()
    vim.hl.on_yank { timeout = 50 }
  end,
})

local skip_trim_ft = {
  markdown = true,
  diff = true,
}

vim.api.nvim_create_autocmd("BufWritePre", {
  group = user_group,
  pattern = "*",
  callback = function()
    if vim.bo.buftype ~= "" or not vim.bo.modifiable or vim.bo.binary or skip_trim_ft[vim.bo.filetype] then
      return
    end
    local save = vim.fn.winsaveview()
    vim.cmd([[keepjumps %s/\s\+$//e]])
    vim.fn.winrestview(save)
  end,
})
