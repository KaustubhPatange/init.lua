-- TypeScript / JavaScript language server, picked per project:
--
--   * Project has `node_modules/typescript/lib/tsserver.js` (TypeScript 5 / 6):
--     `ts_ls`, which runs that project's own tsserver.
--   * Otherwise (TypeScript 7+ ships no tsserver.js, or no TypeScript at all):
--     `tsc --lsp`, TypeScript 7's native server. nvim-lspconfig's `tsc` config
--     prefers the project's TypeScript 7 and falls back to Mason's.
--
-- Few examples on local config, @see util/local-config.lua
--
-- local tsc = require("kp.plugins.config.lsp.tsc")
-- tsc.setup({
--   settings = { ... },
-- })

local util = require("kp.plugins.config.lsp.util")
local M = {}

local function has_tsserver(bufnr)
  return vim.fs.root(bufnr, function(name, path)
    return name == "node_modules" and vim.uv.fs_stat(path .. "/node_modules/typescript/lib/tsserver.js") ~= nil
  end) ~= nil
end

M.config = {
  on_attach = function(client, bufnr)
    -- Formatting is left to conform (prettier / biome).
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false

    nnoremap("<leader>lo", function()
      vim.lsp.buf.code_action { context = { only = { "source.organizeImports" }, diagnostics = {} }, apply = true }
    end, "Organize imports", { buffer = bufnr })
  end,
}

function M.setup(merge_config)
  local final = merge_config and util.deep_merge(M.config, merge_config) or M.config

  local default_root_dir = {
    tsc = vim.lsp.config.tsc.root_dir,
    ts_ls = vim.lsp.config.ts_ls.root_dir,
  }

  vim.lsp.config("tsc", vim.tbl_extend("force", final, {
    root_dir = function(bufnr, on_dir)
      if not has_tsserver(bufnr) then
        default_root_dir.tsc(bufnr, on_dir)
      end
    end,
  }))
  vim.lsp.config("ts_ls", vim.tbl_extend("force", final, {
    init_options = { maxTsServerMemory = 16000 }, -- big projects run out of the default heap
    root_dir = function(bufnr, on_dir)
      if has_tsserver(bufnr) then
        default_root_dir.ts_ls(bufnr, on_dir)
      end
    end,
  }))
  vim.lsp.enable { "tsc", "ts_ls" }
end

return M
