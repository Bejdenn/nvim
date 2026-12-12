return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        cooklang = {
          cmd = {
            "cook",
            "lsp",
          },
          filetypes = { "cook" },
        },
      },
    },
  },
}
