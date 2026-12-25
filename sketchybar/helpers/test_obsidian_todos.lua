-- 待办角标：当天缓存走纯 Lua，不是当天的才跑脚本（假 sbar + 临时 vault）
-- 用法：lua ~/dotfiles/sketchybar/helpers/test_obsidian_todos.lua
local root = arg[0]:match("^(.*)/helpers/[^/]+$") or "."
local vault = os.tmpname()
os.remove(vault)
os.execute("mkdir -p '" .. vault .. "/Settings/cache'")
package.path = root .. "/?.lua;" .. root .. "/?/init.lua;" .. package.path
package.preload["icons"] = function() return {} end
package.preload["colors"] = function()
  return setmetatable({ red = 1, blue = 2, grey = 3, with_alpha = function(c) return c end }, { __index = function() return 0 end })
end
package.preload["settings"] = function() return { font = { numbers = "x", text = "x" } } end
package.preload["helpers.obsidian_vault"] = function()
  return { path = function() return vault end, name = function() return "v" end }
end
local items, execs = {}, {}
sbar = {
  add = function(_, name, props)
    local it = { name = name, props = {} }
    function it:set(p) for k, v in pairs(p) do self.props[k] = v end end
    function it:subscribe() return self end
    if type(props) == "table" then it:set(props) end
    items[name] = it
    return it
  end,
  exec = function(cmd, cb) table.insert(execs, { cmd = cmd, cb = cb }) end,
}
local function write_cache(date)
  local f = io.open(vault .. "/Settings/cache/today-focus.json", "w")
  f:write(string.format('{"date": "%s", "today": 6, "overdue": 1, "items": [{"kind": "today"}, {"kind": "overdue"}]}', date))
  f:close()
end
local ok = true
local function check(name, cond, extra) print((cond and "PASS " or "FAIL ") .. name .. (extra and ("  " .. extra) or "")); ok = ok and cond end

write_cache(os.date("%Y-%m-%d"))
dofile(root .. "/items/widgets/obsidian_todos.lua")
local todo = items["widgets.obsidian_todos"]
check("today's cache read in Lua, no process", todo.props.label.string == "6·1" and todo.props.label.color == 1 and #execs == 0, todo.props.label.string)

write_cache("2000-01-01")
execs = {}
dofile(root .. "/items/widgets/obsidian_todos.lua")
check("stale cache falls back to script", #execs == 1 and execs[1].cmd:match("json 0"))
execs[1].cb({ today = 3, overdue = 0 })
check("script result painted", items["widgets.obsidian_todos"].props.label.string == "3")

os.execute("rm -rf '" .. vault .. "'")
os.exit(ok and 0 or 1)
