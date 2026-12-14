vim.o.foldcolumn = "0" -- '0' is not bad
vim.o.foldlevel = 99   -- Using ufo provider need a large value, feel free to decrease the value
vim.o.foldlevelstart = 99
vim.o.foldenable = true

local handler = function(virtText, lnum, endLnum, width, truncate)
  local newVirtText = {}
  local suffix = (" 󰡏 %d "):format(endLnum - lnum)
  local sufWidth = vim.fn.strdisplaywidth(suffix)
  local targetWidth = width - sufWidth
  local curWidth = 0
  for _, chunk in ipairs(virtText) do
    local chunkText = chunk[1]
    local chunkWidth = vim.fn.strdisplaywidth(chunkText)
    if targetWidth > curWidth + chunkWidth then
      table.insert(newVirtText, chunk)
    else
      chunkText = truncate(chunkText, targetWidth - curWidth)
      local hlGroup = chunk[2]
      table.insert(newVirtText, { chunkText, hlGroup })
      chunkWidth = vim.fn.strdisplaywidth(chunkText)
      -- str width returned from truncate() may less than 2nd argument, need padding
      if curWidth + chunkWidth < targetWidth then suffix = suffix .. (" "):rep(targetWidth - curWidth - chunkWidth) end
      break
    end
    curWidth = curWidth + chunkWidth
  end
  table.insert(newVirtText, { suffix, "MoreMsg" })
  return newVirtText
end

-- Treesitter folds end on the line of the closing bracket. When that line goes
-- on with more code (`} else {`, `} catch (e) {`, `) {`, `).map {`), closing the
-- fold would hide it too, so end the fold one line earlier to keep it visible.
local function treesitter_folds(bufnr)
  local ranges = require("ufo").getFolds(bufnr, "treesitter")
  if type(ranges) ~= "table" then return ranges end
  local result = {}
  for _, range in ipairs(ranges) do
    local last = vim.api.nvim_buf_get_lines(bufnr, range.endLine, range.endLine + 1, false)[1] or ""
    local rest = last:match "^%s*[%)%]}]+%s*(.-)%s*$"
    if rest and rest ~= "" and not rest:match "^[,;%)%]}]+$" then range.endLine = range.endLine - 1 end
    if range.endLine > range.startLine then table.insert(result, range) end
  end
  return result
end

require("ufo").setup {
  fold_virt_text_handler = handler,
  close_fold_kinds = {},
  provider_selector = function() return { treesitter_folds, "indent" } end,

  preview = {
    win_config = {
      border = { "", "─", "", "", "", "─", "", "" },
      winhighlight = "Normal:Folded",
      winblend = 0,
    },
  },
}

-- Mapping
nnoremap("zR", require("ufo").openAllFolds, "Open all folds")
nnoremap("zM", require("ufo").closeAllFolds, "Close all folds")
