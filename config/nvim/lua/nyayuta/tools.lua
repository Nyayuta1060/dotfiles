local M = {}

function M.executable(name, fallback)
  local path = vim.fn.exepath(name)
  if path ~= "" then
    return path
  end

  if fallback and vim.fn.executable(vim.fn.expand(fallback)) == 1 then
    return vim.fn.expand(fallback)
  end

  return nil
end

return M
