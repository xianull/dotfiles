local icons = require("icons")
local island = require("items.widgets.sys_island")
local sysmon = require("helpers.sysmon")

local cpu = sysmon.graph("widgets.cpu", icons.cpu, { drawing = island.expanded, curve = true })

-- 数据来自 sys_load（见 helpers/sysmon.lua 的 watch）；还有 env.user_load / env.sys_load
sysmon.watch(cpu, function(env)
  local load = tonumber(env.total_load)
  if load then
    sysmon.show(cpu, load, 60, 80)
  else
    sysmon.idle(cpu)
  end
end)

cpu:subscribe("mouse.clicked", function(env)
  sbar.exec("open -a 'Activity Monitor'")
end)

-- Bracket and padding managed by wifi.lua (shared cpu+wifi bracket)
