-- Clean up markdown links in LSP floats (hover, signature help).
--
-- Servers like kotlin-lsp and jdtls turn doc references (KDoc `[element]`,
-- Javadoc `{@link Foo}`) into markdown links with very long targets, e.g.
-- `[element](jar:///.../kotlinx-serialization-json-jvm-1.13.0-sources.jar!/...)`.
-- The float soft-wraps on the raw text and only then conceals the target,
-- so every hidden URL still takes up its width and breaks the text into
-- odd lines and blank gaps. Links are not clickable in the float anyway,
-- so keep only the link text.

local M = {}

local function strip_links(line)
  -- Skip images (`![alt](src)`), only rewrite plain links.
  return (line:gsub("(!?)%[([^%]]*)%]%(([^%)]*)%)", function(bang, text, target)
    if bang ~= "" then return nil end
    if text == "" then return "" end
    -- Web links read as prose; everything else is a code reference.
    if target:match "^https?://" or text:find("`", 1, true) then return text end
    return "`" .. text .. "`"
  end))
end

local function clean_contents(contents)
  local in_fence = false
  local result = {}
  for _, line in ipairs(contents) do
    local is_fence = line:match "^%s*```" or line:match "^%s*~~~"
    -- Some servers put a code fence right after text; keep a gap before it.
    if is_fence and not in_fence and #result > 0 and result[#result] ~= "" then table.insert(result, "") end
    if is_fence then in_fence = not in_fence end
    table.insert(result, in_fence and line or strip_links(line))
  end
  return result
end

function M.setup()
  local open_floating_preview = vim.lsp.util.open_floating_preview
  ---@diagnostic disable-next-line: duplicate-set-field
  vim.lsp.util.open_floating_preview = function(contents, syntax, opts, ...)
    if syntax == "markdown" and type(contents) == "table" then contents = clean_contents(contents) end
    return open_floating_preview(contents, syntax, opts, ...)
  end
end

return M
