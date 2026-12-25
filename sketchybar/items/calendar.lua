local settings = require("settings")
local colors = require("colors")

-- Padding item required because of bracket
sbar.add("item", { position = "right", width = settings.group_paddings })

local cal = sbar.add("item", "calendar", {
  icon = { drawing = false },
  label = {
    color = colors.white,
    padding_right = 10,
    padding_left = 10,
    align = "right",
    font = { family = settings.font.numbers, size = 12.0 },
  },
  position = "right",
  update_freq = 0,  -- 不轮询：下面按整分对齐着走（原来 30 秒一次，最多晚 30 秒）
  padding_left = 1,
  padding_right = 1,
  -- 背景交给 items/init.lua 的 bg_cal 胶囊，避免双重底
  background = { drawing = false },
  click_script = "open -a 'Calendar'"
})

-- Padding item required because of bracket
sbar.add("item", { position = "right", width = settings.group_paddings })

-- 每到整分走一次；醒来 / 重载时重新对齐（gen 让旧的那条定时链自己停掉）
local cal_gen = 0
local function cal_tick(g)
  if g ~= cal_gen then return end
  cal:set({ label = os.date("%b.%d %H:%M") })
  sbar.delay(60 - os.time() % 60, function() cal_tick(g) end)
end
local function cal_restart()
  cal_gen = cal_gen + 1
  cal_tick(cal_gen)
end
cal:subscribe({ "forced", "system_woke" }, cal_restart)
cal_restart()
