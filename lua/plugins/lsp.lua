-- Language servers and tools for languages without a LazyVim lang extra.
-- Servers covered by extras (gopls, vtsls, pyright, jdtls, rust-analyzer, ...)
-- are installed by the extras themselves; do not list them here, because
-- mason-lspconfig auto-enables every installed server and duplicates clash.
return {
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "bash-language-server",
        "css-lsp",
        -- "erlang-ls", -- needs an Erlang/OTP toolchain (erl, escript); re-enable once installed
        "helm-ls",
        "html-lsp",
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- python-lsp-server duplicates basedpyright + ruff diagnostics.
        pylsp = { enabled = false },
      },
    },
  },
}
