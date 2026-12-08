local M = {}

local namespace = vim.api.nvim_create_namespace("opendiff.inline")

local function text(lines)
  if #lines == 0 then return "" end
  return table.concat(lines, "\n") .. "\n"
end

local function render(buffer, base)
  vim.api.nvim_buf_clear_namespace(buffer, namespace, 0, -1)
  local current = vim.api.nvim_buf_get_lines(buffer, 0, -1, false)
  local hunks = vim.text.diff(text(base), text(current), { result_type = "indices" })

  for _, hunk in ipairs(hunks) do
    local base_start, base_count, start, count = unpack(hunk)
    for line = start, start + count - 1 do
      vim.api.nvim_buf_set_extmark(buffer, namespace, line - 1, 0, { line_hl_group = "DiffAdd" })
    end
    if base_count > 0 then
      local removed = {}
      for line = base_start, base_start + base_count - 1 do
        removed[#removed + 1] = { { base[line], "DiffDelete" } }
      end
      -- A pure deletion reports the line before the gap, so the removed text goes above the next line.
      local row = count > 0 and start - 1 or start
      local above = row < #current
      vim.api.nvim_buf_set_extmark(buffer, namespace, above and row or math.max(#current - 1, 0), 0, {
        virt_lines = removed,
        virt_lines_above = above,
      })
    end
  end
end

function M.attach(buffer, base)
  local group = vim.api.nvim_create_augroup("opendiff.inline." .. buffer, { clear = true })
  vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
    group = group,
    buffer = buffer,
    callback = function() render(buffer, base) end,
  })
  render(buffer, base)
end

function M.detach(buffer)
  pcall(vim.api.nvim_del_augroup_by_name, "opendiff.inline." .. buffer)
  if vim.api.nvim_buf_is_valid(buffer) then vim.api.nvim_buf_clear_namespace(buffer, namespace, 0, -1) end
end

return M
