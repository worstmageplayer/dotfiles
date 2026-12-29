local M = {}

local mode_map = {
  n = { label = "NORMAL", hl = "StModeNormal" },
  no = { label = "NORMAL", hl = "StModeNormal" },
  nt = { label = "NORMAL", hl = "StModeNormal" },
  i = { label = "INSERT", hl = "StModeInsert" },
  ic = { label = "INSERT", hl = "StModeInsert" },
  ix = { label = "INSERT", hl = "StModeInsert" },
  v = { label = "VISUAL", hl = "StModeVisual" },
  V = { label = "V-LINE", hl = "StModeVisual" },
  ["\22"] = { label = "V-BLOCK", hl = "StModeVisual" },
  s = { label = "SELECT", hl = "StModeVisual" },
  S = { label = "S-LINE", hl = "StModeVisual" },
  ["\19"] = { label = "S-BLOCK", hl = "StModeVisual" },
  R = { label = "REPLACE", hl = "StModeReplace" },
  Rc = { label = "REPLACE", hl = "StModeReplace" },
  Rx = { label = "REPLACE", hl = "StModeReplace" },
  Rv = { label = "REPLACE", hl = "StModeReplace" },
  c = { label = "COMMAND", hl = "StModeCommand" },
  cv = { label = "COMMAND", hl = "StModeCommand" },
  ce = { label = "COMMAND", hl = "StModeCommand" },
  t = { label = "TERMINAL", hl = "StModeTerminal" },
}

local function setup_highlights()
  local ok, palettes = pcall(require, "catppuccin.palettes")
  local p = ok and palettes.get_palette() or {
    crust = "#11111b",
    surface0 = "#313244",
    overlay1 = "#7f849c",
    subtext0 = "#a6adc8",
    subtext1 = "#bac2de",
    text = "#cdd6f4",
    lavender = "#b4befe",
    green = "#a6e3a1",
    yellow = "#f9e2af",
    peach = "#fab387",
    red = "#f38ba8",
    teal = "#94e2d5",
    sky = "#89dceb",
  }

  local hl = vim.api.nvim_set_hl
  hl(0, "StModeNormal", { fg = p.crust, bg = p.lavender, bold = true })
  hl(0, "StModeInsert", { fg = p.crust, bg = p.green, bold = true })
  hl(0, "StModeVisual", { fg = p.crust, bg = p.yellow, bold = true })
  hl(0, "StModeReplace", { fg = p.crust, bg = p.red, bold = true })
  hl(0, "StModeCommand", { fg = p.crust, bg = p.teal, bold = true })
  hl(0, "StModeTerminal", { fg = p.crust, bg = p.peach, bold = true })

  hl(0, "StBlock", { fg = p.subtext1, bg = p.surface0 })
  hl(0, "StGitAdd", { fg = p.green, bg = p.surface0 })
  hl(0, "StGitChange", { fg = p.yellow, bg = p.surface0 })
  hl(0, "StGitDelete", { fg = p.red, bg = p.surface0 })

  hl(0, "StDiagError", { fg = p.red, bg = p.surface0 })
  hl(0, "StDiagWarn", { fg = p.yellow, bg = p.surface0 })
  hl(0, "StDiagInfo", { fg = p.sky, bg = p.surface0 })
  hl(0, "StDiagHint", { fg = p.teal, bg = p.surface0 })

  hl(0, "StFile", { fg = p.text, bg = "none" })
  hl(0, "StModified", { fg = p.peach, bg = "none" })
  hl(0, "StReadonly", { fg = p.red, bg = "none" })
  hl(0, "StInactive", { fg = p.overlay1, bg = "none" })
end

local function buffer_name(buf)
  local ft = vim.bo[buf].filetype
  if ft == "oil" then
    local ok, oil = pcall(require, "oil")
    if ok then
      local dir = oil.get_current_dir(buf)
      if dir then
        return vim.fn.fnamemodify(dir, ":~")
      end
    end
  end

  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then
    return vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
  end
  return vim.fn.fnamemodify(name, ":t")
end

local function git_and_diag(buf)
  local chunks = {}

  local gs = vim.b[buf].gitsigns_status_dict
  if gs and gs.head and gs.head ~= "" then
    local git_parts = { "%#StBlock# " .. gs.head:gsub("%%", "%%%%") }
    if gs.added and gs.added > 0 then
      table.insert(git_parts, "%#StGitAdd#+" .. gs.added)
    end
    if gs.changed and gs.changed > 0 then
      table.insert(git_parts, "%#StGitChange#~" .. gs.changed)
    end
    if gs.removed and gs.removed > 0 then
      table.insert(git_parts, "%#StGitDelete#-" .. gs.removed)
    end
    table.insert(chunks, table.concat(git_parts, " "))
  end

  local counts = vim.diagnostic.count(buf)
  local diag_parts = {}
  local sev = vim.diagnostic.severity
  if (counts[sev.ERROR] or 0) > 0 then
    table.insert(diag_parts, "%#StDiagError# " .. counts[sev.ERROR])
  end
  if (counts[sev.WARN] or 0) > 0 then
    table.insert(diag_parts, "%#StDiagWarn# " .. counts[sev.WARN])
  end
  if (counts[sev.INFO] or 0) > 0 then
    table.insert(diag_parts, "%#StDiagInfo# " .. counts[sev.INFO])
  end
  if (counts[sev.HINT] or 0) > 0 then
    table.insert(diag_parts, "%#StDiagHint#󰌵 " .. counts[sev.HINT])
  end
  if #diag_parts > 0 then
    table.insert(chunks, table.concat(diag_parts, " "))
  end

  if #chunks == 0 then
    return ""
  end
  return "%#StBlock# " .. table.concat(chunks, "%#StBlock#  ") .. " "
end

function M.render()
  local win = vim.g.statusline_winid
  if not win or not vim.api.nvim_win_is_valid(win) then
    win = vim.api.nvim_get_current_win()
  end
  local buf = vim.api.nvim_win_get_buf(win)

  if vim.bo[buf].filetype == "splash" then
    return "%#StFile#"
  end

  local name = buffer_name(buf):gsub("%%", "%%%%")
  local bt = vim.bo[buf].buftype
  local can_modify = bt == "" or bt == "acwrite"
  local is_special = bt ~= ""
  local mod = (can_modify and vim.bo[buf].modified) and "%#StModified# ●" or ""
  local ro = (not is_special and (vim.bo[buf].readonly or not vim.bo[buf].modifiable)) and "%#StReadonly# " or ""

  if win ~= vim.api.nvim_get_current_win() then
    local inact_mod = (can_modify and vim.bo[buf].modified) and " ●" or ""
    return "%#StInactive# %<" .. name .. inact_mod .. "%=%l:%c "
  end

  local raw_mode = vim.api.nvim_get_mode().mode
  local m = mode_map[raw_mode] or mode_map[raw_mode:sub(1, 1)] or { label = "NORMAL", hl = "StModeNormal" }

  return table.concat({
    "%#", m.hl, "# ", m.label, " ",
    git_and_diag(buf),
    "%<%#StFile# ", name, mod, ro, " ",
    "%=",
    "%#StBlock# %l:%c ",
    "%#", m.hl, "# %3P ",
  })
end

_G.Statusline = M

setup_highlights()

local group = vim.api.nvim_create_augroup("native-statusline", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", {
  group = group,
  callback = setup_highlights,
})
vim.api.nvim_create_autocmd("DiagnosticChanged", {
  group = group,
  callback = function()
    vim.cmd.redrawstatus()
  end,
})
vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "GitSignsUpdate",
  callback = function()
    vim.cmd.redrawstatus()
  end,
})

vim.o.statusline = "%!v:lua.Statusline.render()"

return M
