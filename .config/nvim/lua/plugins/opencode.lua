-- ~/.config/nvim/lua/plugins/opencode.lua
-- Plugin: https://github.com/nickjvandyke/opencode.nvim
-- Mirrors the layout of kiro.lua: <leader>o* instead of <leader>k*.

-- Only load if opencode is installed
if vim.fn.executable("opencode") == 0 then
  return {}
end

local opencode_cmd = "opencode"

-- Same placement as kiro.lua (vertical split on the right, no focus steal).
---@type snacks.terminal.Opts
local terminal_opts = {
  win = { position = "right", enter = false },
}

-- Custom prompts: single source of truth for the select() menu and the keymaps.
-- Built-ins (explain, review, document, test, fix, optimize, implement, diagnostics)
-- already exist in the plugin; only the extra ones are defined here.
local extra_prompts = {
  refactor = "Suggest refactoring improvements for @this",
  format   = "Reformat @this to follow standard style conventions",
  commit   = "Write a conventional commit message for the staged changes. Do not commit.",
}

-- { key, prompt text or select() name, description, modes }
local prompt_keys = {
  { "<leader>oe", "Explain @this and its context",                    "OpenCode Explain"     },
  { "<leader>or", "Review @this for correctness and readability",     "OpenCode Review"      },
  { "<leader>od", "Add comments documenting @this",                   "OpenCode Document"    },
  { "<leader>ot", "Add tests for @this",                              "OpenCode Test"        },
  { "<leader>of", "Fix @diagnostics",                                 "OpenCode Fix"         },
  { "<leader>oO", "Optimize @this for performance and readability",   "OpenCode Optimize"    },
  { "<leader>oi", "Implement @this",                                  "OpenCode Implement"   },
  { "<leader>oD", "Explain @diagnostics",                             "OpenCode Diagnostics" },
  { "<leader>oR", extra_prompts.refactor,                             "OpenCode Refactor"    },
  { "<leader>oF", extra_prompts.format,                               "OpenCode Format"      },
  { "<leader>om", extra_prompts.commit,                               "OpenCode Commit Msg"  },
}

local keys = {
  { "<leader>o", group = "OpenCode", mode = { "n", "x" } }, -- which-key group

  -- Chat / session control
  { "<leader>oo", function() require("snacks.terminal").toggle(opencode_cmd, terminal_opts) end,
    desc = "OpenCode Toggle" },
  { "<leader>oa", function() require("opencode").ask("@this: ") end,
    desc = "OpenCode Ask", mode = { "n", "x" } },
  { "<leader>os", function() require("opencode").select() end,
    desc = "OpenCode Select", mode = { "n", "x" } },
  { "<leader>ob", function() require("opencode").ask("@buffer: ") end,
    desc = "OpenCode Ask (buffer)" },
  { "<leader>oB", function() require("opencode").ask("@buffers: ") end,
    desc = "OpenCode Ask (open buffers)" },
  { "<leader>on", function() require("opencode").command("session.new") end,
    desc = "OpenCode New Session" },
  { "<leader>ox", function() require("opencode").command("session.interrupt") end,
    desc = "OpenCode Stop" },

  -- Operator: `go{motion}` / `goo` (dot-repeatable)
  { "go",  function() return require("opencode").operator("@this ") end,
    desc = "Send range to OpenCode", mode = { "n", "x" }, expr = true },
  { "goo", function() return require("opencode").operator("@this ") .. "_" end,
    desc = "Send line to OpenCode", expr = true },
}

for _, p in ipairs(prompt_keys) do
  table.insert(keys, {
    p[1],
    function() require("opencode").prompt(p[2]) end,
    desc = p[3],
    mode = { "n", "x" },
  })
end

return {
  {
    "nickjvandyke/opencode.nvim",
    -- Defaults to `main` (OpenCode v2). For OpenCode v1 use: version = "*"
    keys = keys,
    -- Ask input, Select picker and the terminal server use snacks.nvim,
    -- which LazyVim already provides (configured in snacks.lua).
    init = function()
      ---@type opencode.Opts
      vim.g.opencode_opts = {
        server = {
          start = function()
            require("snacks.terminal").open(opencode_cmd, terminal_opts)
          end,
        },
        select = {
          prompts = extra_prompts, -- merged over the built-in prompts
        },
      }

      -- Reveal the terminal when OpenCode starts working (event name per upstream docs).
      vim.api.nvim_create_autocmd("User", {
        pattern = "OpencodeEvent:session.execution.started",
        callback = function()
          local win = require("snacks.terminal").get(opencode_cmd, { create = false })
          if win then win:show() end
        end,
      })
    end,
  },
}
