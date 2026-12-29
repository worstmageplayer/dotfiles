local servers = {
  lua_ls = {
    before_init = function(params, config)
      local path = (params.workspaceFolders and params.workspaceFolders[1] and vim.uri_to_fname(params.workspaceFolders[1].uri))
        or params.rootPath
        or vim.fn.getcwd()
      if path and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc")) then
        return
      end

      config.settings.Lua = vim.tbl_deep_extend("force", config.settings.Lua or {}, {
        runtime = { version = "LuaJIT" },
        workspace = {
          checkThirdParty = false,
          library = { vim.env.VIMRUNTIME },
        },
      })
    end,
    settings = { Lua = {} },
  },

  clangd = {},

  qmlls = {
    cmd = { "qmlls6" },
    filetypes = { "qml", "qmljs" },
  },

  rust_analyzer = {
    settings = {
      ["rust-analyzer"] = {
        check = { command = "clippy" },
        cargo = { allFeatures = true },
        procMacro = { enable = true },
      },
    },
  },
}

local ok_blink, blink = pcall(require, "blink.cmp")
local capabilities = ok_blink and blink.get_lsp_capabilities() or vim.lsp.protocol.make_client_capabilities()

for server, config in pairs(servers) do
  config.capabilities = vim.tbl_deep_extend("force", capabilities, config.capabilities or {})
  vim.lsp.config(server, config)
  vim.lsp.enable(server)
end

vim.g.autoformat = false

vim.keymap.set("n", "<leader>tf", function()
  vim.g.autoformat = not vim.g.autoformat
  vim.notify("Format on save: " .. (vim.g.autoformat and "on" or "off"))
end, { desc = "Toggle format on save", silent = true })

local lsp_group = vim.api.nvim_create_augroup("user-lsp", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
  group = lsp_group,
  callback = function(ev)
    local buf = ev.buf
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc, silent = true })
    end

    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    map("n", "gl", vim.diagnostic.open_float, "Line diagnostics")
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "LSP code action")
    map({ "n", "x" }, "<leader>cf", function()
      vim.lsp.buf.format({ bufnr = buf, async = true })
    end, "Format buffer")
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = lsp_group,
  callback = function(ev)
    if not vim.g.autoformat then
      return
    end
    local clients = vim.lsp.get_clients({ bufnr = ev.buf, method = "textDocument/formatting" })
    if #clients > 0 then
      vim.lsp.buf.format({ bufnr = ev.buf, timeout_ms = 2000 })
    end
  end,
})
