-- Shared Neovim config for all Advent of Code years (advent/<year>/dayN.zig).
-- Loaded via 'exrc' when nvim is started in this directory (re-run :trust
-- after editing this file).
--
-- :RunFile  (<space>b in init.lua)
-- :RunTests (<space>t in init.lua)
--
-- Years with a runner.zig (2026+), where solutions export
--   pub fn solve1(init: std.process.Init, input: []const u8) !T
--   pub fn solve2(...) (optional)
-- go through the runner:
--   :RunFile  prints the result for input/<day>.txt
--   :RunTests runs the day file's `test` blocks, then checks
--             input/examples/<day>.txt against its expected results
-- Other years `zig run` / `zig test` the file directly.
--
-- Commands run from the file's own directory (e.g. advent/2025/), so
-- relative paths like "input/day1.txt" resolve for every year.

local function save_and_run(buf, dir, cmd)
  vim.api.nvim_buf_call(buf, function()
    vim.cmd("write")
  end)
  vim.cmd("!cd " .. vim.fn.shellescape(dir) .. " && " .. cmd)
end

vim.api.nvim_create_autocmd({ "BufNewFile", "BufReadPost" }, {
  pattern = "*.zig",
  callback = function(args)
    local buf = args.buf
    local path = vim.api.nvim_buf_get_name(buf)
    local dir = vim.fn.fnamemodify(path, ":h")
    local file = vim.fn.fnamemodify(path, ":t")
    local name = vim.fn.fnamemodify(path, ":t:r")
    local uses_runner = name ~= "runner" and vim.fn.filereadable(dir .. "/runner.zig") == 1

    local function run(mode)
      if uses_runner then
        local runner = "zig run --dep solution -Mroot=runner.zig -Msolution="
          .. vim.fn.shellescape(file) .. " -- " .. mode .. " " .. vim.fn.shellescape(name)
        if mode == "test" then
          -- Run the day file's own `test` blocks, then the examples; both always run.
          runner = "echo '== unit tests =='; zig test " .. vim.fn.shellescape(file)
            .. "; echo; echo '== examples =='; " .. runner
        end
        save_and_run(buf, dir, runner)
      else
        save_and_run(buf, dir, "zig " .. (mode == "run" and "run" or "test") .. " " .. vim.fn.shellescape(file))
      end
    end

    vim.api.nvim_buf_create_user_command(buf, "RunFile", function()
      run("run")
    end, { desc = "Save and run current Zig file (real input in runner years)" })

    vim.api.nvim_buf_create_user_command(buf, "RunTests", function()
      run("test")
    end, { desc = "Save and test current Zig file (example check in runner years)" })
  end,
})
