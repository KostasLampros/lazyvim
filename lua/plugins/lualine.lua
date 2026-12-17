-- Statusline (bottom bar).
-- This fully replaces LazyVim's lualine opts, but starts as a copy of them
-- (LazyVim/lua/lazyvim/plugins/ui.lua) so you can edit everything here.
-- Sections: a | b | c ............ x | y | z
return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  opts = function()
    -- PERF: skip lualine's own require wrapper
    local lualine_require = require("lualine_require")
    lualine_require.require = require

    local icons = LazyVim.config.icons

    -- Name of the git repo (top folder containing .git) of the current buffer,
    -- or nil when not in a repo. Cached per buffer so it isn't looked up on every redraw.
    local function project_name()
      local file = vim.api.nvim_buf_get_name(0)
      if vim.b.project_root_for ~= file then
        local root = vim.fs.root(0, ".git")
        vim.b.project_root = root and vim.fs.basename(root) or false
        vim.b.project_root_for = file
      end
      return vim.b.project_root or nil
    end

    -- restore the statusline that LazyVim hides on the start screen
    vim.o.laststatus = vim.g.lualine_laststatus

    local opts = {
      options = {
        theme = "auto",
        globalstatus = vim.o.laststatus == 3,
        disabled_filetypes = { statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard" } },
      },
      sections = {
        -- far left: vim mode
        lualine_a = { "mode" },
        lualine_b = {
          -- project name: folder name of the git repo the current file is in
          -- (shown only inside a git repo)
          {
            function()
              return "󱉭 " .. project_name()
            end,
            cond = function()
              return project_name() ~= nil
            end,
            color = function()
              return { fg = Snacks.util.color("Special"), gui = "bold" }
            end,
          },
          -- git branch
          "branch",
        },

        lualine_c = {
          -- LSP diagnostics counts
          {
            "diagnostics",
            symbols = {
              error = icons.diagnostics.Error,
              warn = icons.diagnostics.Warn,
              info = icons.diagnostics.Info,
              hint = icons.diagnostics.Hint,
            },
          },
          -- filetype icon + file path
          { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
          { LazyVim.lualine.pretty_path() },
        },

        lualine_x = {
          -- Snacks profiler status
          Snacks.profiler.status(),
          -- noice: pending command (e.g. typed keys)
          -- stylua: ignore
          {
            function() return require("noice").api.status.command.get() end,
            cond = function() return package.loaded["noice"] and require("noice").api.status.command.has() end,
            color = function() return { fg = Snacks.util.color("Statement") } end,
          },
          -- noice: mode messages (e.g. "recording @q")
          -- stylua: ignore
          {
            function() return require("noice").api.status.mode.get() end,
            cond = function() return package.loaded["noice"] and require("noice").api.status.mode.has() end,
            color = function() return { fg = Snacks.util.color("Constant") } end,
          },
          -- debugger status
          -- stylua: ignore
          {
            function() return "  " .. require("dap").status() end,
            cond = function() return package.loaded["dap"] and require("dap").status() ~= "" end,
            color = function() return { fg = Snacks.util.color("Debug") } end,
          },
          -- lazy.nvim plugin updates available
          -- stylua: ignore
          {
            require("lazy.status").updates,
            cond = require("lazy.status").has_updates,
            color = function() return { fg = Snacks.util.color("Special") } end,
          },
          -- git diff (+added ~modified -removed) from gitsigns
          {
            "diff",
            symbols = {
              added = icons.git.added,
              modified = icons.git.modified,
              removed = icons.git.removed,
            },
            source = function()
              local gitsigns = vim.b.gitsigns_status_dict
              if gitsigns then
                return {
                  added = gitsigns.added,
                  modified = gitsigns.changed,
                  removed = gitsigns.removed,
                }
              end
            end,
          },
        },

        -- position in file: percentage + line:col
        lualine_y = {
          { "progress", separator = " ", padding = { left = 1, right = 0 } },
          { "location", padding = { left = 0, right = 1 } },
        },

        -- far right: clock
        lualine_z = {
          function()
            return " " .. os.date("%R")
          end,
        },
      },
      extensions = { "neo-tree", "lazy", "fzf" },
    }

    -- trouble.nvim: show current code symbol (breadcrumbs) in section c
    if vim.g.trouble_lualine and LazyVim.has("trouble.nvim") then
      local trouble = require("trouble")
      local symbols = trouble.statusline({
        mode = "symbols",
        groups = {},
        title = false,
        filter = { range = true },
        format = "{kind_icon}{symbol.name:Normal}",
        hl_group = "lualine_c_normal",
      })
      table.insert(opts.sections.lualine_c, {
        symbols and symbols.get,
        cond = function()
          return vim.b.trouble_lualine ~= false and symbols.has()
        end,
      })
    end

    return opts
  end,
}
