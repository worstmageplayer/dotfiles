local servers = {
  lua_ls = {
    on_init = function(client, _)
      local path = vim.fn.getcwd()
      if vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc') then
        return
      end

      client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
        runtime = { version = 'LuaJIT' },
        workspace = {
          checkThirdParty = false,
          library = { vim.env.VIMRUNTIME },
        },
      })
    end,
    settings = { Lua = {} },
  },

  pyright = {},
  ts_ls = {},
  clangd = {},

  qmlls = {
    cmd = { "qmlls6" },
    filetypes = { "qml", "qmljs" },
  },

  rust_analyzer = {
    root_markers = { 'Cargo.toml' },
    settings = {
      ['rust-analyzer'] = {
        check = { command = 'clippy' },
        cargo = { allFeatures = true },
        procMacro = { enable = true },
      },
    },
  },
}

local capabilities = require('blink.cmp').get_lsp_capabilities()

for server, config in pairs(servers) do
  config.capabilities = vim.tbl_deep_extend('force', capabilities, config.capabilities or {})
  vim.lsp.config(server, config)
  vim.lsp.enable(server)
end
