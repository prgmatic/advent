vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function(args)
    local buf = args.buf
    local path = vim.api.nvim_buf_get_name(buf)

    if path == "" then
      return
    end

    local ext = vim.fn.fnamemodify(path, ":e")
    if ext ~= "zig" then
      return
    end

    -- Set buffer-local makeprg, save buffer before running
    vim.api.nvim_create_user_command("RunFile", function()
      -- Save buffer
      vim.api.nvim_buf_call(buf, function()
        vim.cmd("write")
      end)
      vim.cmd("!" .. "zig run " .. vim.fn.shellescape(path))
    end, { desc = "Save and run current Zig file" })

    -- Create RunTests command that saves buffer first
    vim.api.nvim_buf_create_user_command(buf, "RunTests", function()
      -- Save buffer
      vim.api.nvim_buf_call(buf, function()
        vim.cmd("write")
      end)
      -- Run tests
      vim.cmd("!" .. "zig test " .. vim.fn.shellescape(path))
    end, { desc = "Save buffer and run Zig tests for current file" })
  end,
})

