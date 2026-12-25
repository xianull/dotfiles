-- zen 方案下所有主题的文字对比度（不碰真实 bar）
-- 用法：lua ~/dotfiles/sketchybar/helpers/test_zen_contrast.lua
local root = arg[0]:match("^(.*)/helpers/[^/]+$") or "."
package.path = root .. "/?.lua;" .. package.path
local cs = require("helpers.color_schemes")
local schemes = cs.schemes

local function lum(c)
  local l = 0
  for i, w in ipairs({ 0.2126, 0.7152, 0.0722 }) do
    local v = ((c >> (24 - 8 * i)) & 0xff) / 255
    l = l + w * (v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4)
  end
  return l
end
local function ratio(a, b)
  a, b = lum(a), lum(b)
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
end
local function over(top, bottom, alpha)
  local out = 0xff
  for s = 16, 0, -8 do
    local t, b = (top >> s) & 0xff, (bottom >> s) & 0xff
    out = (out << 8) | math.floor(b + (t - b) * alpha + 0.5)
  end
  return out
end
assert(math.abs(ratio(0xffffffff, 0xff000000) - 21) < 0.01) -- 已知值：白对黑 = 21

-- 跟壁纸取色的主题是运行时算的：拿几种壁纸色代进去（深蓝灰、黑、白、几档中灰、饱和红 / 绿）
for _, top in ipairs({ 0xff343c62, 0xff000000, 0xffffffff, 0xff707070, 0xff767676, 0xff808080, 0xff959595, 0xffb03020, 0xff30c050 }) do
  schemes[string.format("wallpaper_%06x", top & 0xffffff)] = cs.wallpaper_palette(top)
end

local MIN = { white = 4, grey = 3, red = 3, orange = 3, yellow = 3, green = 3, blue = 3, cyan = 3, magenta = 3 }
local n, bad = 0, 0
for name, s in pairs(schemes) do
  local c = { with_alpha = function(x) return x end, bg2 = s.bg2, bg3 = s.bg3 }
  for k in pairs(MIN) do c[k] = s[k] end
  package.loaded.colors, package.loaded["layouts.zen"] = c, nil
  local zen = require("layouts.zen")
  local function check(what, got, min)
    if got < min - 0.001 then bad = bad + 1; print(string.format("FAIL %s %s %.2f < %.1f", name, what, got, min)) end
  end
  for k, min in pairs(MIN) do check(k, ratio(c[k], c.bg1), min) end
  check("selected space", ratio(c.white, over(c.blue, c.bg1, zen.settings.spaces.active_alpha)), 3)
  n = n + 1
end
print(n .. " themes, " .. bad .. " failures")
os.exit(bad == 0 and 0 or 1)
