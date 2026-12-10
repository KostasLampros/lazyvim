-- Global markdownlint-cli2 config for all repos.
-- Rules live in ~/.config/nvim/.markdownlint-cli2.yaml
local cfg = vim.fn.stdpath("config") .. "/.markdownlint-cli2.yaml"

return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters = {
        ["markdownlint-cli2"] = {
          args = { "--config", cfg, "-" },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters = {
        ["markdownlint-cli2"] = {
          prepend_args = { "--config", cfg },
        },
      },
    },
  },
}
