-- 歌词排版的自检（假 sbar，不碰真实 bar）
-- 用法：lua ~/dotfiles/sketchybar/helpers/test_media_lyric.lua
local root = arg[0]:match("^(.*)/helpers/[^/]+$") or "."
package.path = root .. "/?.lua;" .. root .. "/?/init.lua;" .. package.path
package.preload["icons"] = function() return setmetatable({}, { __index = function() return {} end }) end
package.preload["colors"] = function()
  return setmetatable({ with_alpha = function() return 0 end }, { __index = function() return 0 end })
end
package.preload["settings"] = function() return { font = { text = "x" }, group_paddings = 5 } end
local items = {}
local function item(_, name)
  local it = { props = {} }
  local function merge(dst, src)
    for k, v in pairs(src) do
      if type(v) == "table" and type(dst[k]) == "table" then merge(dst[k], v) else dst[k] = v end
    end
  end
  function it:set(p) merge(self.props, p) end
  function it:subscribe() return self end
  function it:query() return {} end
  items[name or #items] = it
  return it
end
local execs, timers = {}, {}
sbar = { add = item, exec = function(cmd, cb) execs[#execs + 1] = { cmd, cb } end, delay = function(d, f) timers[#timers + 1] = { d, f } end, animate = function(_, _, f) f() end, set = function() end, subscribe = function() end }

local m = dofile(root .. "/items/media.lua")
local fit, W = m.fit_lyric, m.MAX_LYRIC_W

local t, size, w = fit("I'll Wait")
assert(t == "I'll Wait" and size == 12 and w <= W) -- 短句：大号整句

local line = "Couple thousand miles is just a little drive"
assert(fit(line) == line and select(2, fit(line)) == 12) -- 44 个西文：12 号整句

line = "If you could look down, then you got more room to fall" -- 54 个：12 号放不下，缩到 11 号整句
t, size, w = fit(line)
assert(t == line and size == 11 and w <= W, t)

line = "But they don't know a thing about us and they never will no matter what"
t, size, w = fit(line) -- 11 号也放不下：截断加 …，截在词尾
local head = t:sub(1, -4)
assert(size == 11 and w <= W and t:sub(-3) == "…", t)
assert(line:sub(1, #head) == head and line:sub(#head + 1, #head + 1) == " ", t)

t, size, w = fit(string.rep("长", 40)) -- 汉字按字截断，不切半个字
head = t:sub(1, -4)
assert(size == 11 and w <= W and head == string.rep("长", #head // 3), t)
assert(w == m.measure_text(t, size))

-- 整条链路：get_media → dump → 对时 → 本地定时器换句
local function answer(pat, out)
  for i = #execs, 1, -1 do
    if execs[i][1]:find(pat, 1, true) and execs[i][2] then
      local cb = execs[i][2]
      execs[i][2] = nil
      cb(out)
      return true
    end
  end
end
local function lyric() return items["media.lyric"].props.label.string end
assert(answer("get_media.sh", "playing|Music|歌|人\n"))
assert(answer("get_lyrics.sh dump", "BUSY\n")) -- 别处在抓：不能当成没有这首歌，隔一会儿重试
timers[#timers][2]()
assert(answer("get_lyrics.sh dump", "1.000\t第一句\n5.000\t第二句\n9.000\t第三句\n"))
-- 歌词到手立刻对时（kick），不用等下一个 tick；0.8 + 0.45 ≥ 1.0
assert(answer("get_lyrics.sh pos", "0.8\n"))
assert(lyric() == "第一句", lyric())
-- 4.0 + 0.45 还没到 5.0：不换句，但挂了一个 ~0.55s 的定时器，到点换句，不再问 osascript
assert(answer("get_lyrics.sh pos", "4.0\n") == nil)
local before = #timers
for i = #timers, 1, -1 do -- 下一次对时（RESYNC 的那个定时器）
  if timers[i][1] == 7 then timers[i][2](); break end
end
assert(answer("get_lyrics.sh pos", "4.0\n"))
assert(lyric() == "第一句", lyric())
local swap
for i = #timers, before, -1 do
  if timers[i][1] > 0.4 and timers[i][1] < 0.7 then swap = timers[i][2]; break end
end
swap()
assert(lyric() == "第二句", lyric())
-- 兜底轮询的 get_media 顺手带回位置（毫秒）：直接拿来对时，不再单独问 get_lyrics.sh pos
for i = #timers, 1, -1 do
  if timers[i][1] == 45 then timers[i][2](); break end
end
assert(answer("get_media.sh", "playing|Music|歌|人|9000\n"))
assert(lyric() == "第三句", lyric())
assert(answer("get_lyrics.sh pos", "0\n") == nil)
print("ok")
