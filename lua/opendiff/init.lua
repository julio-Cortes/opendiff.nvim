local git = require("opendiff.git")
local inline = require("opendiff.inline")

local M = {}

local STATUS_SIGN = { added = "A", deleted = "D", modified = "M" }

local review

local function show()
  local file = review.files[review.index]
  if not file then return end
  if review.buffer then inline.detach(review.buffer) end

  review.bases[file.path] = review.bases[file.path] or git.base(review.root, file)
  local path = vim.fs.joinpath(review.root, file.path)
  vim.api.nvim_win_call(review.main_window, function() vim.cmd.edit(vim.fn.fnameescape(path)) end)
  review.buffer = vim.api.nvim_win_get_buf(review.main_window)
  inline.attach(review.buffer, review.bases[file.path])
end

local function render_list()
  local lines = {}
  for _, file in ipairs(review.files) do
    lines[#lines + 1] = STATUS_SIGN[file.status] .. " " .. file.path
  end
  if #lines == 0 then lines = { "No changes against HEAD" } end
  vim.bo[review.list_buffer].modifiable = true
  vim.api.nvim_buf_set_lines(review.list_buffer, 0, -1, false, lines)
  vim.bo[review.list_buffer].modifiable = false
end

local function list_keymaps()
  local map = function(key, action) vim.keymap.set("n", key, action, { buffer = review.list_buffer, nowait = true }) end
  map("<CR>", function()
    review.index = vim.api.nvim_win_get_cursor(review.list_window)[1]
    show()
  end)
  map("R", M.refresh)
  map("q", M.close)
end

function M.open()
  local root = git.root(vim.fn.getcwd())
  vim.cmd.tabnew()
  review = {
    root = root,
    files = git.changes(root),
    bases = {},
    index = 1,
    tab = vim.api.nvim_get_current_tabpage(),
    main_window = vim.api.nvim_get_current_win(),
    list_buffer = vim.api.nvim_create_buf(false, true),
  }
  vim.bo[review.list_buffer].filetype = "opendiff"
  review.list_window = vim.api.nvim_open_win(review.list_buffer, true, { split = "left", width = 40 })
  vim.wo[review.list_window].cursorline = true
  vim.wo[review.list_window].winfixwidth = true
  render_list()
  list_keymaps()
  show()
end

function M.refresh()
  review.files = git.changes(review.root)
  review.bases = {}
  review.index = math.min(review.index, math.max(#review.files, 1))
  render_list()
  show()
end

function M.close()
  if review.buffer then inline.detach(review.buffer) end
  vim.cmd.tabclose({ args = { vim.api.nvim_tabpage_get_number(review.tab) } })
  review = nil
end

return M
