local ts = require("nvim-treesitter")

ts.setup()

local installed = {}
for _, lang in ipairs(ts.get_installed("parsers")) do
  installed[lang] = true
end

local missing = {}
for _, lang in ipairs(require("plugins.parsers")) do
  if not installed[lang] then
    table.insert(missing, lang)
  end
end

if #missing > 0 then
  ts.install(missing)
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
  callback = function(ev)
    pcall(vim.treesitter.start, ev.buf)
  end,
})
