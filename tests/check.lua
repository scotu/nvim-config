local init = assert(loadfile("init.lua"))
local path = "nvim-pack-lock.json"
local lock = vim.json.decode(table.concat(vim.fn.readfile(path), "\n")).plugins
for name, plugin in pairs(lock) do
  assert(type(plugin.rev) == "string" and #plugin.rev == 40 and plugin.rev:match("^%x+$"),
    path .. ": expected a full revision for " .. name)
end
if arg[1] == "--staged" then return end

-- Exercise config startup with deterministic doubles. Neither vim.pack nor
-- treesitter may download anything. The actual plugin APIs need manual checks.
local seen = {}
vim.pack.add = function(specs)
  for _, spec in ipairs(specs) do
    local url = type(spec) == "string" and spec or spec.src
    local name = vim.fs.basename(url)
    assert(lock[name] and lock[name].src == url, path .. ": missing or mismatched " .. name)
    seen[name] = true
  end
end
for _, mod in ipairs({ "cyberdream", "blink.cmp", "conform", "herdr-nvim", "render-markdown" }) do
  package.loaded[mod] = { setup = function() end }
end
package.loaded["nvim-treesitter"] = { install = function() end }
package.loaded.lint = { linters = {}, try_lint = function() end }
vim.cmd.colorscheme = function() end
local enabled
vim.lsp.enable = function(servers) enabled = servers end
init()
for name in pairs(lock) do
  assert(seen[name], path .. ": stale pin " .. name)
end
assert(vim.tbl_contains(enabled, "ruff"), "init.lua: expected ruff to be enabled")
assert(vim.diagnostic.config().virtual_text, "init.lua: expected virtual text diagnostics")
