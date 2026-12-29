local logo = {
  "⠀⠀⠀⠀⠀⠀⠀⣰⣾⣶⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
  "⠀⠀⠀⠀⠀⠀⢀⣿⣿⣿⡿⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
  "⠀⠀⠀⠀⠀⣠⣿⣿⣟⠋⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
  "⠀⠀⠀⠀⣴⣿⡿⣿⣿⣿⡆⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
  "⠀⠀⣠⠾⠋⠁⠀⣿⣿⣿⣥⣶⣤⣤⣀⠀⣀⠀⢀⣀⣀⣀⣠⣤⣤⣤⣶⣦⣄⡀",
  "⠀⠀⠀⢀⣠⣤⣶⣿⣿⣿⣿⠿⠿⠟⠋⢸⣿⣿⣿⣿⣿⣿⠿⠿⠿⣿⣿⣿⣿⠷",
  "⢴⣶⣿⣿⣿⡿⣿⣿⣿⣿⣇⠀⠀⠀⠀⠀⣿⣿⣿⠉⠁⠀⠀⠀⢰⣿⣿⣿⠏⠀",
  "⠀⠉⠙⠋⠀⣰⣿⣿⣿⣿⡿⢿⣿⣷⡄⠀⢸⣿⣿⡇⠀⠀⠀⢀⣾⣿⣿⡿⠀⠀",
  "⠀⠀⠀⠀⣰⣿⣿⣿⣿⣿⡇⠀⠈⠉⠁⠀⢀⣿⣿⣷⣴⣶⣶⣾⣿⣿⣿⠁⠀⠀",
  "⠀⠀⠀⣰⣿⠿⠃⢸⣿⣿⡇⠀⠀⠀⠀⠀⠈⠻⢿⣿⡿⠿⠟⠿⠛⠛⠁⠀⠀⠀",
  "⠀⣀⠼⠛⠁⠀⠀⢸⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⠉⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
  "⠈⠁⠀⠀⠀⠀⠀⢸⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
  "⠀⠀⠀⠀⠀⠀⠀⣸⣿⣿⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
  "⠀⠀⠀⠀⠀⠀⠀⠙⠻⠿⠇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
}

local ns = vim.api.nvim_create_namespace("native-splash")

local function set_hl()
  local ok, palettes = pcall(require, "catppuccin.palettes")
  local fg = ok and palettes.get_palette().lavender or "#b4befe"
  vim.api.nvim_set_hl(0, "SplashLogo", { fg = fg })
end

local function render(buf, win)
  if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_win_is_valid(win) then
    return
  end

  local win_w = vim.api.nvim_win_get_width(win)
  local win_h = vim.api.nvim_win_get_height(win)

  local logo_w = 0
  for _, line in ipairs(logo) do
    logo_w = math.max(logo_w, vim.fn.strdisplaywidth(line))
  end

  local pad_top = math.max(0, math.floor((win_h - #logo) / 2))
  local pad_left = string.rep(" ", math.max(0, math.floor((win_w - logo_w) / 2)))

  local lines = {}
  for _ = 1, pad_top do
    table.insert(lines, "")
  end
  for _, line in ipairs(logo) do
    table.insert(lines, pad_left .. line)
  end

  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false

  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for i = pad_top, pad_top + #logo - 1 do
    vim.api.nvim_buf_set_extmark(buf, ns, i, 0, {
      end_row = i,
      end_col = #lines[i + 1],
      hl_group = "SplashLogo",
    })
  end
end

local group = vim.api.nvim_create_augroup("native-splash", { clear = true })
local from_stdin = false

vim.api.nvim_create_autocmd("StdinReadPre", {
  group = group,
  callback = function()
    from_stdin = true
  end,
})

vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_hl })

vim.api.nvim_create_autocmd("VimEnter", {
  group = group,
  once = true,
  callback = function()
    if from_stdin or vim.fn.argc() > 0 then
      return
    end
    local buf = vim.api.nvim_get_current_buf()
    if vim.api.nvim_buf_get_name(buf) ~= "" or vim.bo[buf].filetype ~= "" then
      return
    end
    local cur = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    if #cur > 1 or (cur[1] or "") ~= "" then
      return
    end

    set_hl()

    local splash = vim.api.nvim_create_buf(false, true)
    local win = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_buf(win, splash)
    if vim.api.nvim_buf_is_valid(buf) then
      pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end

    vim.bo[splash].buftype = "nofile"
    vim.bo[splash].bufhidden = "wipe"
    vim.bo[splash].buflisted = false
    vim.bo[splash].swapfile = false
    vim.bo[splash].filetype = "splash"

    local saved = {
      number = vim.wo[win].number,
      relativenumber = vim.wo[win].relativenumber,
      signcolumn = vim.wo[win].signcolumn,
      list = vim.wo[win].list,
      cursorline = vim.wo[win].cursorline,
      foldcolumn = vim.wo[win].foldcolumn,
    }

    local splash_wo = {
      number = false,
      relativenumber = false,
      signcolumn = "no",
      list = false,
      cursorline = false,
      foldcolumn = "0",
    }
    for opt, val in pairs(splash_wo) do
      vim.api.nvim_set_option_value(opt, val, { win = win, scope = "local" })
    end

    render(splash, win)

    vim.api.nvim_create_autocmd({ "VimResized", "WinResized" }, {
      group = group,
      buffer = splash,
      callback = function()
        if vim.api.nvim_win_is_valid(win) and vim.api.nvim_buf_is_valid(splash) then
          render(splash, win)
        end
      end,
    })

    local restored = false
    vim.api.nvim_create_autocmd({ "BufWinLeave", "BufWipeout" }, {
      group = group,
      buffer = splash,
      callback = function()
        if restored then
          return
        end
        restored = true
        if vim.api.nvim_win_is_valid(win) then
          for opt, val in pairs(saved) do
            vim.api.nvim_set_option_value(opt, val, { win = win, scope = "local" })
          end
        end
      end,
    })

    local function new_buffer()
      vim.cmd("enew")
    end
    vim.keymap.set("n", "i", function()
      new_buffer()
      vim.cmd("startinsert")
    end, { buffer = splash, silent = true })
    vim.keymap.set("n", "e", new_buffer, { buffer = splash, silent = true })
  end,
})
