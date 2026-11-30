local gh = function(repo)
  return "https://github.com/" .. repo
end

vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("pack-build", { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if kind ~= "install" and kind ~= "update" then
      return
    end

    if name == "blink.cmp" then
      if vim.fn.executable("cargo") == 1 then
        vim.system({ "cargo", "build", "--release" }, { cwd = ev.data.path }):wait()
      else
        vim.notify("blink.cmp: cargo not found, falling back to the Lua matcher", vim.log.levels.WARN)
      end
    end

    if name == "nvim-treesitter" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      package.loaded["nvim-treesitter"] = nil
      local ts = require("nvim-treesitter")
      ts.setup()
      if kind == "install" then
        ts.install(require("plugins.parsers")):wait(300000)
      else
        ts.update():wait(300000)
      end
    end
  end,
})

vim.pack.add({
  { src = gh("catppuccin/nvim"), name = "catppuccin" },
  { src = gh("nvim-tree/nvim-web-devicons") },
  { src = gh("nvim-lua/plenary.nvim") },
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
  { src = gh("neovim/nvim-lspconfig") },
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  { src = gh("stevearc/oil.nvim") },
  { src = gh("ibhagwan/fzf-lua") },
  { src = gh("nvim-lualine/lualine.nvim") },
  { src = gh("lewis6991/gitsigns.nvim") },
  { src = gh("goolord/alpha-nvim") },
  { src = gh("obsidian-nvim/obsidian.nvim"), version = vim.version.range("*") },
})

local modules = {
  "catppuccin",
  "treesitter",
  "blink",
  "lsp",
  "oil",
  "fzf-lua",
  "lualine",
  "gitsigns",
  "alpha",
  "obsidian",
}

for _, name in ipairs(modules) do
  local ok, err = pcall(require, "plugins." .. name)
  if not ok then
    vim.notify(("plugins.%s failed: %s"):format(name, err), vim.log.levels.ERROR)
  end
end
