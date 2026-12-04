-- Shared Neovim config for all Advent of Code years (advent/<year>/dayN.zig).
-- Loaded via 'exrc' when nvim is started in this directory.
--
-- :RunFile  - save and `zig run` the current file
-- :RunTests - save and `zig test` the current file
--
-- Commands run from the file's own directory (e.g. advent/2025/), so
-- relative paths like "input/day1.txt" resolve for every year.

local function run_zig(buf, subcmd)
  local path = vim.api.nvim_buf_get_name(buf)
  vim.api.nvim_buf_call(buf, function()
    vim.cmd("write")
  end)
  local dir = vim.fn.fnamemodify(path, ":h")
  local file = vim.fn.fnamemodify(path, ":t")
  vim.cmd("!cd " .. vim.fn.shellescape(dir) .. " && zig " .. subcmd .. " " .. vim.fn.shellescape(file))
end

vim.api.nvim_create_autocmd({ "BufNewFile", "BufReadPost" }, {
  pattern = "*.zig",
  callback = function(args)
    local buf = args.buf

    vim.api.nvim_buf_create_user_command(buf, "RunFile", function()
      run_zig(buf, "run")
    end, { desc = "Save and run current Zig file" })

    vim.api.nvim_buf_create_user_command(buf, "RunTests", function()
      run_zig(buf, "test")
    end, { desc = "Save buffer and run Zig tests for current file" })
  end,
})
