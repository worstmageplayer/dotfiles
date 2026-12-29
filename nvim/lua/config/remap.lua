-- Custom keymap helper
local map = vim.keymap.set
local opts = function(desc) return { desc = desc, noremap = true, silent = true } end

-- <leader> mappings
map("n", "<leader>?", function()
  local keymaps = vim.list_extend(
    vim.api.nvim_get_keymap(""),
    vim.api.nvim_buf_get_keymap(0, "")
  )
  local results, seen = {}, {}

  local leader_pat = "^" .. vim.pesc(vim.g.mapleader)
  for _, keymap in ipairs(keymaps) do
    if keymap.lhs:find(leader_pat) then
      local desc = keymap.desc or ""
      local lhs = keymap.lhs:gsub(leader_pat, "<leader>")
      local key = keymap.mode .. ":" .. lhs
      if not seen[key] then
        seen[key] = true
        table.insert(results, string.format("%-5s %-15s %s", keymap.mode, lhs, desc))
      end
    end
  end

  table.sort(results, function(a, b)
    return a:lower() < b:lower()
  end)

  if #results == 0 then return end

  local max_w = 0
  for _, line in ipairs(results) do
    max_w = math.max(max_w, vim.fn.strdisplaywidth(line))
  end
  local width = math.min(max_w + 4, math.max(20, vim.o.columns - 4))
  local height = math.min(#results, math.max(5, math.min(30, vim.o.lines - 4)))

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, results)
  vim.api.nvim_set_option_value("buftype", "nofile", { buf = buf, scope = "local" })
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf, scope = "local" })
  vim.api.nvim_set_option_value("bufhidden", "wipe", { buf = buf, scope = "local" })

  local win = vim.api.nvim_open_win(buf, true, {
    title = "Leader Mappings",
    title_pos = "center",
    relative = "editor",
    width = width,
    height = height,
    row = math.max(0, math.floor((vim.o.lines - height) / 2)),
    col = math.max(0, math.floor((vim.o.columns - width) / 2)),
    border = "rounded",
    style = "minimal",
  })

  vim.keymap.set("n", "<leader>", "<nop>", { buffer = buf, nowait = true, silent = true })
  vim.keymap.set("n", "<Esc>", function()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end, { buffer = buf, nowait = true, silent = true })

  vim.api.nvim_create_autocmd("WinLeave", {
    buffer = buf,
    once = true,
    callback = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
    end,
  })
end, opts("Show <leader> mappings"))

-- Refactor
map("n", "<leader>rs", function()
  vim.ui.input({ prompt = "Search: " }, function(search)
    if not search or search == "" then return end

    vim.ui.input({ prompt = "Replace: " }, function(replace)
      if not replace then return end

      local pat = vim.fn.escape(search, "/")
      local rep = vim.fn.escape(replace, [[\/&~]])
      local cmd = string.format("%%s/%s/%s/gce", pat, rep)
      pcall(vim.cmd, cmd)
    end)
  end)
end, opts("Replace search"))
map("n", "<leader>rn", function() vim.lsp.buf.rename() end, opts("LSP rename"))
map("n", "<leader>rw", function()
  local word = vim.fn.expand("<cword>")
  if not word or word == "" then return end

  local target_win = vim.api.nvim_get_current_win()

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_option_value("buftype", "prompt", { buf = buf, scope = "local" })
  vim.api.nvim_set_option_value("bufhidden", "wipe", { buf = buf, scope = "local" })
  local prompt = "replace '" .. word .. "' with: "
  vim.fn.prompt_setprompt(buf, prompt)

  local height = 1
  local width = math.min(math.max(40, #prompt + 16), math.max(20, vim.o.columns - 4))

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "cursor",
    width = width,
    height = height,
    row = -3,
    col = -math.floor(width / 2),
    style = "minimal",
    border = "rounded",
    title = "replace",
    title_pos = "center",
  })

  vim.api.nvim_set_current_win(target_win)
  local escaped_word = vim.fn.escape(word, [[\/]])
  local pattern = "\\V\\<" .. escaped_word .. "\\>"
  local match_id = vim.fn.matchadd("Search", pattern)

  local function cleanup()
    if vim.api.nvim_buf_is_valid(buf) then
      vim.fn.prompt_setcallback(buf, function() end)
    end

    if vim.api.nvim_win_is_valid(target_win) then
      pcall(vim.fn.matchdelete, match_id, target_win)
    end

    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end

  vim.fn.prompt_setcallback(buf, function(replace)
    if not replace or replace == "" then
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
      return
    end

    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
    local rep = vim.fn.escape(replace, [[\/&~]])
    local cmd = string.format("%%s/%s/%s/gce", pattern, rep)
    pcall(vim.cmd, cmd)
  end)

  vim.keymap.set("n", "<esc>", function()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end, { buffer = buf, nowait = true, silent = true })

  vim.api.nvim_create_autocmd("WinLeave", {
    buffer = buf,
    once = true,
    callback = cleanup
  })

  vim.api.nvim_set_current_win(win)
  vim.cmd("startinsert")
end, opts("Replace word"))

-- Terminal
map("n", "<leader>t", '<cmd>terminal<CR>', opts("Terminal"))

-- File Explorer
map("n", "<leader>q", '<cmd>Oil<CR>', opts(":Ex"))

-- Write and quit
map("n", "<leader>wq", '<cmd>wq<CR>', opts("Write and Quit"))

-- Search next/prev opening brace and center the view
map('n', '<A-[>', [[/\v\{<CR>zz]], opts("Search next '{' and centers"))
map('n', '<A-]>', [[?\v\{<CR>zz]], opts("Search prev '{' and centers"))

-- Scroll half-page and center the cursor
map('n', '<C-u>', [[<C-u>zz]], opts(""))
map('n', '<C-d>', [[<C-d>zz]], opts(""))

map('n', 'j', [[v:count == 0 ? 'gj' : 'j']], { expr = true, silent = true })
map('n', 'k', [[v:count == 0 ? 'gk' : 'k']], { expr = true, silent = true })

-- Next/prev search result and center + open folds
map('n', 'n', [[nzzzv]], opts(""))
map('n', 'N', [[Nzzzv]], opts(""))

-- Paste over selection without yanking it
map('x', 'p', [["_dP]], opts("Paste over selection without yanking it"))

-- Move selected lines down/up in visual mode
map('x', 'J', ":m '>+1<CR>gv=gv", opts("Move selected lines down"))
map('x', 'K', ":m '<-2<CR>gv=gv", opts("Move selected lines up"))

-- Join lines without moving the cursor
map('n', 'J', "mzJ`z", opts("Join lines without moving the cursor"))

-- System clipboard
map('n', '<leader>y', '"+y', opts("Yank to System Clipboard"))
map('x', '<leader>y', '"+y', opts("Yank to System Clipboard"))
map("n", "<leader>p", '"+p', opts("Paste from System Clipboard"))
map("n", "<leader>P", '"+P', opts("Paste from System Clipboard"))
map("x", "<leader>p", '"+p', opts("Paste from System Clipboard"))
map("x", "<leader>P", '"+P', opts("Paste from System Clipboard"))

-- Disable accidental Q (Ex mode)
map('n', 'Q', "<nop>", opts(""))

-- Selection
map('n', '<leader>v', [[v]], opts("Visual mode"))
map('n', '<leader>va', [[ggVG]], opts("Visual select all"))
map('n', '<leader>vw', [[viw]], opts("Visual select word"))
map('n', '<leader>vf', function ()
  local node = vim.treesitter.get_node()
  if not node then return end

  while node do
    local t = node:type()
    if (t:find("function") or t:find("method"))
      and not t:find("call")
      and not t:find("declarator")
      and not t:find("signature")
      and not t:find("index")
    then
      break
    end
    node = node:parent()
  end

  if not node then return end

  local start_row, start_col, end_row, end_col = node:range()
  if end_col == 0 then
    end_row = math.max(start_row, end_row - 1)
    local line = vim.api.nvim_buf_get_lines(0, end_row, end_row + 1, false)[1] or ""
    end_col = math.max(0, #line - 1)
  else
    end_col = end_col - 1
  end

  vim.api.nvim_win_set_cursor(0, { start_row + 1, start_col })
  vim.cmd("normal! v")
  vim.api.nvim_win_set_cursor(0, { end_row + 1, end_col })
end, opts("Visual select function"))

-- Fuzzy finder (fzf-lua)
map("n", "<leader>fl", function() require("fzf-lua").files() end, opts("Find files"))
map("n", "<leader>fg", function() require("fzf-lua").live_grep() end, opts("Live grep"))
map("n", "<leader>fb", function() require("fzf-lua").buffers() end, opts("Find buffers"))
map("n", "<leader>fr", function() require("fzf-lua").oldfiles() end, opts("Recent files"))
map("n", "<leader>fd", function() require("fzf-lua").diagnostics_workspace() end, opts("Workspace diagnostics"))
map("n", "<leader>fs", function() require("fzf-lua").lsp_document_symbols() end, opts("Document symbols"))
map("n", "<leader>fh", function() require("fzf-lua").helptags() end, opts("Help tags"))
