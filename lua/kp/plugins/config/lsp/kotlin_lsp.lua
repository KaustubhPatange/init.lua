-- Few examples on local config, @see util/local-config.lua
--
-- local kotlin_lsp = require("kp.plugins.config.lsp.kotlin_lsp")
-- kotlin_lsp.setup({
--   settings = { ... },
-- })

local util = require("kp.plugins.config.lsp.util")
local M = {}

-- Mason's kotlin-lsp package links the server as `intellij-server`
-- (`kotlin-lsp` was the old name, still used by older nvim-lspconfig).
M.config = {
  cmd = { "intellij-server", "--stdio" },
  -- Prefer the Gradle multi-project root over the nearest module build file,
  -- so one server covers the whole project instead of one per module.
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, { "settings.gradle", "settings.gradle.kts" })
      or vim.fs.root(bufnr, { "pom.xml", "build.gradle", "build.gradle.kts", "workspace.json" })
    if root then on_dir(root) end
  end,
}

function M.setup(merge_config)
  local final = merge_config and util.deep_merge(M.config, merge_config) or M.config
  vim.lsp.config("kotlin_lsp", final)
  vim.lsp.enable("kotlin_lsp")
end

return M
