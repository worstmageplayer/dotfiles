local vault = vim.fn.expand("~/obsidianVault")
if vim.fn.isdirectory(vault) ~= 1 then
  return
end

require("obsidian").setup({
  legacy_commands = false,
  workspaces = {
    {
      name = "obsidian",
      path = "~/obsidianVault",
    },
  },
  picker = {
    name = "fzf-lua",
  },
  ui = {
    enable = false,
  },
  footer = {
    enabled = false,
  },
})

local map = vim.keymap.set
local opts = function(desc)
  return { desc = desc, silent = true }
end

map("n", "<leader>oo", "<cmd>Obsidian quick_switch<CR>", opts("Obsidian quick switch"))
map("n", "<leader>os", "<cmd>Obsidian search<CR>", opts("Obsidian search"))
map("n", "<leader>on", "<cmd>Obsidian new<CR>", opts("Obsidian new note"))
map("n", "<leader>ob", "<cmd>Obsidian backlinks<CR>", opts("Obsidian backlinks"))
map("n", "<leader>ol", "<cmd>Obsidian links<CR>", opts("Obsidian links"))
map("n", "<leader>ot", "<cmd>Obsidian tags<CR>", opts("Obsidian tags"))
map("n", "<leader>oc", "<cmd>Obsidian toggle_checkbox<CR>", opts("Obsidian toggle checkbox"))
