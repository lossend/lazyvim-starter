-- Headless config regression check.
-- Usage: nvim --headless -c "luafile scripts/check.lua"
-- Exits non-zero when startup errors appear or known conflicts come back.
local failures = {}
local function fail(msg)
  failures[#failures + 1] = msg
end

local function finish()
  local errors = vim.tbl_filter(function(line)
    return line:match("^E%d+:") or line:match("Error") ~= nil
  end, vim.split(vim.api.nvim_exec2("messages", { output = true }).output, "\n"))
  for _, line in ipairs(errors) do
    fail("startup message: " .. line)
  end
  if #failures > 0 then
    io.stderr:write("FAIL\n" .. table.concat(failures, "\n") .. "\n")
    vim.cmd("cquit 1")
  else
    io.stdout:write("OK\n")
    vim.cmd("qall!")
  end
end

-- Run after VimEnter: vim.lsp.enable only re-triggers FileType for loaded
-- buffers once v:vim_did_enter is set, matching a real interactive start.
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = vim.schedule_wrap(function()
    vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy" })

    -- Exactly one picker must be registered: snacks.
    local picker = LazyVim.pick.picker
    if not picker or picker.name ~= "snacks" then
      fail("expected snacks picker, got " .. tostring(picker and picker.name))
    end

    -- Dropped extras must stay dropped.
    for _, name in ipairs({ "codeium.nvim", "copilot.lua", "none-ls.nvim", "fzf-lua", "mini.comment", "nvim-notify" }) do
      if require("lazy.core.config").plugins[name] then
        fail("plugin should not be configured: " .. name)
      end
    end
    -- Colorschemes must stay installed and the default must load.
    for _, name in ipairs({ "tokyonight.nvim", "solarized.nvim", "catppuccin" }) do
      if not require("lazy.core.config").plugins[name] then
        fail("colorscheme plugin missing: " .. name)
      end
    end
    if vim.g.colors_name ~= "tokyonight-storm" then
      fail("expected colorscheme tokyonight-storm, got " .. tostring(vim.g.colors_name))
    end

    if not require("lazy.core.config").plugins["sidekick.nvim"] then
      fail("sidekick.nvim is not configured")
    end

    -- Python buffers must get basedpyright + ruff and never pylsp/pyright.
    local dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
    vim.fn.writefile({}, dir .. "/pyproject.toml")
    local tmp = dir .. "/check.py"
    vim.fn.writefile({ "x: int = 1" }, tmp)
    vim.cmd.edit(tmp)
    vim.wait(20000, function()
      local names = vim.tbl_map(function(c)
        return c.name
      end, vim.lsp.get_clients({ bufnr = 0 }))
      return vim.tbl_contains(names, "basedpyright") and vim.tbl_contains(names, "ruff")
    end, 200)
    local names = vim.tbl_map(function(c)
      return c.name
    end, vim.lsp.get_clients({ bufnr = 0 }))
    table.sort(names)
    for _, bad in ipairs({ "pylsp", "pyright" }) do
      if vim.tbl_contains(names, bad) then
        fail("unexpected python LSP attached: " .. bad)
      end
    end
    for _, want in ipairs({ "basedpyright", "ruff" }) do
      if not vim.tbl_contains(names, want) then
        fail("missing python LSP: " .. want .. " (attached: " .. table.concat(names, ",") .. ")")
      end
    end
    vim.fn.delete(dir, "rf")
    finish()
  end),
})
