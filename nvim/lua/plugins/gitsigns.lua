require("gitsigns").setup({
  on_attach = function(bufnr)
    local gs = require("gitsigns")
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, silent = true })
    end

    map("n", "]h", function()
      if vim.wo.diff then
        vim.cmd.normal({ "]c", bang = true })
      else
        gs.nav_hunk("next")
      end
    end, "Next git hunk")

    map("n", "[h", function()
      if vim.wo.diff then
        vim.cmd.normal({ "[c", bang = true })
      else
        gs.nav_hunk("prev")
      end
    end, "Prev git hunk")

    map("n", "<leader>hp", gs.preview_hunk_inline, "Preview git hunk")
    map("n", "<leader>hs", gs.stage_hunk, "Stage git hunk")
    map("v", "<leader>hs", function()
      gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Stage git hunk")
    map("n", "<leader>hr", gs.reset_hunk, "Reset git hunk")
    map("v", "<leader>hr", function()
      gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Reset git hunk")
    map("n", "<leader>hb", function()
      gs.blame_line({ full = true })
    end, "Git blame line")
    map("n", "<leader>hd", gs.diffthis, "Git diff buffer")
  end,
})
