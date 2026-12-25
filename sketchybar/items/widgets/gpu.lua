local settings = require("settings")
local sysmon = require("helpers.sysmon")
local island = require("items.widgets.sys_island")

-- GPU 占用：IOAccelerator 的 "Device Utilization %"（不用 root，sys_load 里读）。
-- SF Symbols 里 cpu 和 gpu 的图标几乎一样（都是芯片），去掉文字前缀后分不清；
-- GPU 用 Nerd Font 的显卡图标（󰢮）
local gpu = sysmon.graph("widgets.gpu", "󰢮", {
  drawing = island.expanded,
  icon_font = { family = settings.font.icons, style = "Bold", size = 16.0 },
})

sysmon.watch(gpu, function(env)
  local load = tonumber(env.gpu)
  if load then
    sysmon.show(gpu, load, 60, 80)
  else
    sysmon.idle(gpu)
  end
end)

gpu:subscribe("mouse.clicked", function()
  sbar.exec("open -a 'Activity Monitor'")
end)

return gpu
