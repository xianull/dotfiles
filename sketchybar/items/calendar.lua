local settings = require("settings")
local colors = require("colors")

-- 方案可选：放中间（settings.calendar.position = "center"），拆成「日期 | 时间」两半，各贴屏幕中线一侧。
-- q / e 是 sketchybar 的「刘海左 / 右」：没有刘海时两半拼在一起，有刘海时自动分到两边，不会被挡住。
local cfg = settings.calendar or {}
local center = cfg.position == "center"
local HALF_W = 92 -- 两半等宽，整体才正好居中
local WEEK = { "周日", "周一", "周二", "周三", "周四", "周五", "周六" }

local function gap()
  if not center then sbar.add("item", { position = "right", width = settings.group_paddings }) end
end

local function add(name, position, color, size)
  return sbar.add("item", name, {
    icon = { drawing = false },
    label = {
      color = color,
      padding_right = 10,
      padding_left = 10,
      align = center and "center" or "right",
      width = center and HALF_W or nil,
      font = { family = settings.font.numbers, size = size },
    },
    position = position,
    update_freq = 0,  -- 不轮询：下面按整分对齐着走（原来 30 秒一次，最多晚 30 秒）
    padding_left = center and 0 or 1,
    padding_right = center and 0 or 1,
    -- 背景交给 items/init.lua 的 bg_cal 胶囊，避免双重底
    background = { drawing = false },
    click_script = "open -a 'Calendar'"
  })
end

gap()
local date = center and add("calendar.date", "q", colors.grey, 12.0)
local cal = add("calendar", center and "e" or "right", colors.white, cfg.size or 12.0)
gap()

-- 每到整分走一次；醒来 / 重载时重新对齐（gen 让旧的那条定时链自己停掉）
local cal_gen = 0
local function cal_tick(g)
  if g ~= cal_gen then return end
  if date then
    date:set({ label = WEEK[os.date("*t").wday] .. os.date(" %m/%d") })
    cal:set({ label = os.date("%H:%M") })
  else
    cal:set({ label = os.date("%b.%d %H:%M") })
  end
  sbar.delay(60 - os.time() % 60, function() cal_tick(g) end)
end
local function cal_restart()
  cal_gen = cal_gen + 1
  cal_tick(cal_gen)
end
cal:subscribe({ "forced", "system_woke" }, cal_restart)
cal_restart()
