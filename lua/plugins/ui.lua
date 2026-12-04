return {
  {
    "aserowy/tmux.nvim",
    config = function()
      local tmux = require("tmux")

      local function navigate(direction)
        return function()
          tmux["move_" .. direction]()
        end
      end

      local function navigate_from_insert(direction)
        return function()
          vim.cmd.stopinsert()
          vim.schedule(navigate(direction))
        end
      end

      local function navigate_from_terminal(direction)
        return function()
          local keys = vim.api.nvim_replace_termcodes("<C-\\><C-n>", true, false, true)
          vim.api.nvim_feedkeys(keys, "n", false)
          vim.schedule(navigate(direction))
        end
      end

      tmux.setup()

      local directions = {
        ["<C-h>"] = "left",
        ["<C-j>"] = "bottom",
        ["<C-k>"] = "top",
        ["<C-l>"] = "right",
      }

      for key, direction in pairs(directions) do
        vim.keymap.set("n", key, navigate(direction), { silent = true, desc = "Navigate tmux/nvim " .. direction })
        vim.keymap.set("i", key, navigate_from_insert(direction), { silent = true, desc = "Navigate tmux/nvim " .. direction })
        vim.keymap.set("t", key, navigate_from_terminal(direction), { silent = true, desc = "Navigate tmux/nvim " .. direction })
      end

      -- Most terminal stacks send physical Ctrl-h as Backspace, not as a
      -- distinct keycode. Add a normal-mode alias so pane navigation still
      -- works when the terminal collapses Ctrl-h into <BS>.
      vim.keymap.set("n", "<BS>", navigate("left"), { silent = true, desc = "Navigate tmux/nvim left" })
    end,
  },
  -- {
  --   "rcarriga/nvim-notify",
  --   enabled = false,
  -- },
  --
  -- Lazy.nvim
  -- {
  --   "hiasr/vim-zellij-navigator.nvim",
  --   config = function()
  --     require("vim-zellij-navigator").setup()
  --   end,
  -- },
  -- {
  --   "swaits/zellij-nav.nvim",
  --   lazy = true,
  --   event = "VeryLazy",
  --   keys = {
  --     { "<c-h>", "<cmd>ZellijNavigateLeft<cr>", { silent = true, desc = "navigate left or tab" } },
  --     { "<c-j>", "<cmd>ZellijNavigateDown<cr>", { silent = true, desc = "navigate down" } },
  --     { "<c-k>", "<cmd>ZellijNavigateUp<cr>", { silent = true, desc = "navigate up" } },
  --     { "<c-l>", "<cmd>ZellijNavigateRight<cr>", { silent = true, desc = "navigate right or tab" } },
  --   },
  --   opts = {},
  -- },
  {
    "rcarriga/nvim-notify",
    keys = {
      {
        "<leader>un",
        function()
          require("notify").dismiss({ silent = true, pending = true })
        end,
        desc = "Dismiss all Notifications",
      },
    },
    opts = {
      timeout = 2000,
      level = 1,
      fps = 5,
      render = "compact",
      stages = "static",
      max_height = function()
        return math.floor(vim.o.lines * 0.25)
      end,
      max_width = function()
        return math.floor(vim.o.columns * 0.25)
      end,
      on_open = function(win)
        vim.api.nvim_win_set_config(win, { zindex = 100 })
      end,
    },
  },
}
