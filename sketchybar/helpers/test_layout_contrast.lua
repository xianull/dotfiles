-- 每个布局 × 每个主题的文字对比度（不碰真实 bar），外加布局清单和 layouts/ 目录对得上。
-- islands 不测：它是半透明玻璃，底色取决于壁纸。
-- 用法：lua ~/dotfiles/sketchybar/helpers/test_layout_contrast.lua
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
local ACCENT_GROUPS = { "left", "focus", "ai", "chat", "system", "audio", "calendar" }
local function with_alpha(c, a) return (c & 0x00ffffff) | (math.floor(a * 255) << 24) end
local function solid(c) return (c >> 24) >= 0.85 * 255 end

local n, bad = 0, 0
local function fail(...) bad = bad + 1; print("FAIL " .. string.format(...)) end

local function run(layout, name, s)
  local c = { with_alpha = with_alpha, transparent = 0, bg1 = s.bg1, bg2 = s.bg2, bg3 = s.bg3 }
  for k in pairs(MIN) do c[k] = s[k] end
  package.loaded.colors, package.loaded["layouts." .. layout], package.loaded["helpers.capsule"] = c, nil, nil
  local spec = require("layouts." .. layout)
  local cap = { height = 30, corner_radius = 12, bg_alpha = 0.32, border_alpha = 0.08 }
  for k, v in pairs(spec.settings.capsule) do cap[k] = v end
  package.loaded.settings = { capsule = cap }
  local capsule = require("helpers.capsule")
  for _, group in ipairs(ACCENT_GROUPS) do
    -- 文字实际落在哪个底色上：胶囊是实色就是胶囊，否则（透明 / 只是一条线）是栏底
    local bg = capsule(group)
    local under = (solid(bg.color) and bg.height > 10) and bg.color or spec.bar.color
    if not (under and solid(under)) then fail("%s %s %s 没有实色底", layout, name, group); return end
    under = under | 0xff000000
    for k, min in pairs(MIN) do
      local got = ratio(c[k], under)
      if got < min - 0.001 then fail("%s %s %s/%s %.2f < %.1f", layout, name, group, k, got, min) end
    end
    if group == "left" then
      local got = ratio(c.white, over(c.blue, under, spec.settings.spaces.active_alpha))
      if got < 3 then fail("%s %s 选中的空间 %.2f < 3", layout, name, got) end
    end
  end
  n = n + 1
end

package.loaded.colors = { with_alpha = with_alpha, transparent = 0 }
for k in pairs(MIN) do package.loaded.colors[k] = schemes.gruvbox_material[k] end
for _, k in ipairs({ "bg1", "bg2", "bg3" }) do package.loaded.colors[k] = schemes.gruvbox_material[k] end
local listed, files = {}, {}
for _, l in ipairs(require("helpers.layout").all) do listed[#listed + 1] = l[1] end
for f in io.popen('ls "' .. root .. '/layouts"'):lines() do files[#files + 1] = f:match("^(.*)%.lua$") end
table.sort(listed); table.sort(files)
if table.concat(listed, " ") ~= table.concat(files, " ") then fail("布局清单和 layouts/ 不一致") end

for _, layout in ipairs(listed) do
  if layout ~= "islands" then
    for name, s in pairs(schemes) do run(layout, name, s) end
  end
end
print(n .. " layout × theme, " .. bad .. " failures")
os.exit(bad == 0 and 0 or 1)
