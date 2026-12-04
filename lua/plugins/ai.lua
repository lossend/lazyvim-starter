-- AI setup: sidekick.nvim (ai.sidekick extra) hosts agent CLIs such as claude and codex.
-- Sidekick NES needs a GitHub Copilot subscription (copilot LSP server); keep it off.
return {
  {
    "folke/sidekick.nvim",
    opts = {
      nes = { enabled = false },
    },
  },
}
