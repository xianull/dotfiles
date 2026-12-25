local icons = require("icons")
local colors = require("colors")
local settings = require("settings")
local island = require("items.widgets.sys_island")
local sysmon = require("helpers.sysmon")

local cpu_temp = sbar.add("item", "widgets.cpu_temp", {
  position = "right",
  padding_right = 11,
  drawing = island.expanded,
  icon = {
    string = icons.temperature._0,
    color = colors.grey,
    font = { size = 14.0 },
    padding_left = 4,
    padding_right = 2,
  },
  label = {
    string = "--°",
    font = { family = settings.font.numbers, size = 12.0 },
    color = colors.white,
    width = 32, -- 够放 "100°"
    align = "right",
    padding_right = 0,
  },
})

-- 最热的传感器读数：sys_load 里读（和 helpers/cpu_temp 同一套 HID 接口），不再每 5s 起一个进程
sysmon.watch(cpu_temp, function(env)
  local t = tonumber(env.temp)
  if not t then
    cpu_temp:set({
      icon = { string = icons.temperature._0, color = colors.grey },
      label = { string = "--°", color = colors.grey },
    })
    return
  end

  -- Thresholds tuned for hottest-sensor readings on Apple Silicon
  -- (cores can sit at 60-65°C on idle yet jump to 90+ under load).
  -- 平时用前景色（图标淡一点），只有真热了才变橙 / 红；图标的温度计高度仍随温度变
  local icon, color
  if t >= 95 then
    icon, color = icons.temperature._66, colors.red
  elseif t >= 80 then
    icon, color = icons.temperature._66, colors.orange
  elseif t >= 65 then
    icon, color = icons.temperature._33, colors.white
  else
    icon, color = icons.temperature._0, colors.white
  end

  cpu_temp:set({
    icon = { string = icon, color = (color == colors.white) and colors.grey or color },
    label = { string = t .. "°", color = color },
  })
end)

cpu_temp:subscribe("mouse.clicked", function()
  sbar.exec("open -a 'Activity Monitor'")
end)

return cpu_temp
