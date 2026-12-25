-- Zen：一条占满的 gruvbox 实色通栏，组内是比底栏亮一档的扁平胶囊（无边框）。
-- 和 islands 的区别：islands 是透明底栏上一组组半透明玻璃胶囊 + 系统仪表盘；
-- zen 底栏实色、不受壁纸颜色影响，监控类信息不常驻（社区里 compact / zen 预设的做法）。
-- 实现上只是覆盖：栏参数、胶囊颜色、少加载几个组件。组件代码和 islands 共用。
local colors = require("colors")

-- 整体提亮两档（之前 #1d2021 / #282828 太深）：底栏用 bg2（gruvbox soft #32302f），
-- 胶囊比底栏再亮一档用 bg3（#45403d）。胶囊颜色在各组件里写死成 colors.bg1，
-- 所以在组件加载前把 bg1 指到 bg3；方案在任何组件 require 之前加载，这里改得到。
local bar_bg = colors.bg2
colors.bg1 = colors.bg3

-- 主题的灰 / 红 / 橙是按深底配的，放到提亮后的胶囊上看不清（Nord、Dracula 等 6 个主题的灰和 bg3 是同一个颜色，
-- 图标直接消失）。对比度不够的才调、只调到刚好够：强调色往纯白 / 纯黑挪（色相不变），灰往文字色挪。
-- 所有主题一起验：lua helpers/test_zen_contrast.lua
local function rgb(c) return (c >> 16) & 0xff, (c >> 8) & 0xff, c & 0xff end
local function lum(c) -- WCAG 相对亮度
  local function lin(v)
    v = v / 255
    return v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
  end
  local r, g, b = rgb(c)
  return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
end
local pill = lum(colors.bg1)
local function readable(color, toward, min)
  local r, g, b = rgb(color)
  local tr, tg, tb = rgb(toward)
  for step = 0, 20 do
    local function m(a, z) return math.floor(a + (z - a) * step / 20 + 0.5) end
    local c = 0xff000000 | (m(r, tr) << 16) | (m(g, tg) << 8) | m(b, tb)
    local l = lum(c)
    if (math.max(l, pill) + 0.05) / (math.min(l, pill) + 0.05) >= min then return c end
  end
  return 0xff000000 | toward
end
local extreme = lum(colors.white) > pill and 0xffffff or 0x000000
colors.white = readable(colors.white, extreme, 4)
colors.grey = readable(colors.grey, colors.white, 3)
for _, k in ipairs({ "red", "orange", "yellow", "green", "blue", "cyan", "magenta" }) do
  colors[k] = readable(colors[k], extreme, 3)
end

return {
  settings = {
    -- 胶囊不要边框，颜色见文件开头
    capsule = { height = 26, corner_radius = 8, bg_alpha = 1, border_alpha = 0 },
    -- 去噪：空桌面不显示 `—`、番茄钟空闲时不常驻 25:00
    -- 当前桌面高亮沿用默认的主题蓝（和 islands 一致）。原来这里覆盖成 gruvbox 暖黄 0.3，
    -- 是给棕灰的 gruvbox 底栏配的；Wallpaper 主题下底栏跟壁纸走（常是蓝灰），黄叠上去发浑成土棕色
    -- 高亮调淡（默认 0.35）：胶囊本来就亮，再叠 0.35 的蓝，选中的空间号反而最难认
    spaces = { hide_empty = true, active_alpha = 0.2 },
    pomodoro = { hide_idle_time = true },
    -- AI 用量不放数字，放 CodexBar 式的上粗下细两条仪表（颜色按“花得比时间快不快”变）
    ai_usage = { gauge = true },
  },
  bar = {
    height = 34,
    -- 实色：之前 55% 透明时蓝色壁纸会透上来，整条栏发蓝，看不出 gruvbox
    color = colors.with_alpha(bar_bg, 0.95),
    -- 95% 实色底下模糊看不出来，但两块屏上每次重绘都要算一遍，关掉
    blur_radius = 0,
    padding_left = 8,
    padding_right = 8,
  },
  -- 小组件不再覆盖：用默认列表（items/widgets/init.lua），含系统岛（CPU / GPU / 内存 / 温度 / 网速）。
}
