local M = {}

local function run(root, args)
  local result = vim.system(vim.list_extend({ "git" }, args), { cwd = root, text = true }):wait()
  if result.code ~= 0 then error(vim.trim(result.stderr), 0) end
  return result.stdout
end

local function lines(text)
  local result = vim.split(text, "\n", { plain = true })
  if result[#result] == "" then table.remove(result) end
  return result
end

function M.root(directory)
  return vim.trim(run(directory, { "rev-parse", "--show-toplevel" }))
end

--- One Git call lists every change against HEAD, including untracked files.
function M.changes(root)
  local output = run(root, { "status", "--porcelain=v1", "-z", "--no-renames", "--untracked-files=all" })
  local files = {}
  for entry in output:gmatch("([^%z]+)") do
    local code, path = entry:sub(1, 2), entry:sub(4)
    local status = "modified"
    if code == "??" or code:find("A") then status = "added" end
    if code:find("D") then status = "deleted" end
    files[#files + 1] = { path = path, status = status }
  end
  table.sort(files, function(left, right) return left.path < right.path end)
  return files
end

--- Loads the HEAD version only when the file is opened.
function M.base(root, file)
  if file.status == "added" then return {} end
  return lines(run(root, { "show", "HEAD:" .. file.path }))
end

return M
